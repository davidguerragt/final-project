import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import type { DataConnect } from 'firebase-admin/data-connect';

const sql = vi.hoisted(() => ({
  deleteAccount: vi.fn(),
  deleteCategory: vi.fn(),
  deleteTransaction: vi.fn(),
  getAccount: vi.fn(),
  getCategory: vi.fn(),
  getTransaction: vi.fn(),
  insertAccount: vi.fn(),
  insertCategory: vi.fn(),
  insertTransaction: vi.fn(),
  listAccounts: vi.fn(),
  listBudgetTransactions: vi.fn(),
  listBudgets: vi.fn(),
  listCategories: vi.fn(),
  listTransactions: vi.fn(),
  updateAccount: vi.fn(),
  updateCategory: vi.fn(),
  updateTransaction: vi.fn(),
  upsertUser: vi.fn(),
  getUser: vi.fn(),
  getNotificationByDedupeKey: vi.fn(),
  insertNotification: vi.fn(),
  updateNotificationAlert: vi.fn(),
}));

vi.mock('@optio/sql-connect-admin', () => ({
  AccountType: { CASH: 'CASH', BANK: 'BANK' },
  CategoryType: { INCOME: 'INCOME', EXPENSE: 'EXPENSE', BOTH: 'BOTH' },
  TransactionType: { INCOME: 'INCOME', EXPENSE: 'EXPENSE' },
  NotificationType: { BUDGET_LIMIT_REACHED: 'BUDGET_LIMIT_REACHED' },
  ...sql,
}));

import type { AuthGateway } from '../src/shared/auth';
import { createFinanceServiceApp } from '../src/modules/finance/app';

describe('finance REST routes', () => {
  const dc = {
    executeGraphqlRead: vi.fn(),
  } as unknown as DataConnect;
  const authGateway: AuthGateway = {
    verifyIdToken: vi.fn().mockResolvedValue({
      uid: 'user-123',
      email: 'user@example.com',
      emailVerified: true,
      authTime: Math.floor(Date.now() / 1000),
    }),
    deleteUser: vi.fn(),
  };
  let app: ReturnType<typeof createFinanceServiceApp>;

  beforeEach(() => {
    vi.clearAllMocks();
    sql.upsertUser.mockResolvedValue({ data: {} });
    sql.getUser.mockResolvedValue({
      data: {
        user: {
          id: 'user-123',
          email: 'user@example.com',
          profile: null,
        },
      },
    });
    app = createFinanceServiceApp(dc, authGateway);
  });

  afterEach(async () => {
    await app.close();
  });

  it('scopes transaction searches to the authenticated user and preserves filters', async () => {
    vi.mocked(dc.executeGraphqlRead).mockResolvedValue({
      data: {
        transactions: [
          {
            id: 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85',
            accountId: 'aa5c06d5-df6d-4881-a67b-824efb170b67',
            categoryId: '5ba4a830-9b3b-42f3-987d-6a5fffd188be',
            type: 'EXPENSE',
            amountMinor: '2500',
            date: '2025-01-01T12:00:00.000Z',
            description: 'Lunch',
            createdAt: '2025-01-01T12:00:00.000Z',
            updatedAt: '2025-01-01T12:00:00.000Z',
            account: {
              id: 'aa5c06d5-df6d-4881-a67b-824efb170b67',
              userId: 'user-123',
              name: 'Cash',
            },
            category: {
              id: '5ba4a830-9b3b-42f3-987d-6a5fffd188be',
              userId: 'user-123',
              name: 'Food',
              type: 'EXPENSE',
            },
          },
        ],
      },
    });

    const response = await app.inject({
      method: 'GET',
      url: '/v1/transactions?accountId=aa5c06d5-df6d-4881-a67b-824efb170b67&from=2025-01-01T00%3A00%3A00.000Z&to=2025-01-02T00%3A00%3A00.000Z',
      headers: { authorization: 'Bearer valid-token' },
    });

    expect(response.statusCode).toBe(200);
    expect(response.json()).toMatchObject({
      success: true,
      data: [{ amountMinor: '2500', description: 'Lunch' }],
    });
    const query = vi.mocked(dc.executeGraphqlRead).mock.calls[0]?.[0];
    expect(query).toContain('account: { userId: { eq: "user-123" } }');
    expect(query).toContain('accountId: { eq: "aa5c06d5-df6d-4881-a67b-824efb170b67" }');
    expect(query).toContain('date: { ge: "2025-01-01T00:00:00.000Z" }');
    expect(query).toContain('date: { le: "2025-01-02T00:00:00.000Z" }');
  });

  it('does not expose accounts owned by a different user', async () => {
    sql.getAccount.mockResolvedValue({
      data: {
        account: {
          id: 'aa5c06d5-df6d-4881-a67b-824efb170b67',
          userId: 'another-user',
          name: 'Private account',
          type: 'CASH',
          initialBalanceMinor: '0',
          currencyCode: 'USD',
          bankName: null,
          createdAt: '2025-01-01T00:00:00.000Z',
          updatedAt: '2025-01-01T00:00:00.000Z',
          transactions_on_account: [],
        },
      },
    });

    const response = await app.inject({
      method: 'GET',
      url: '/v1/accounts/aa5c06d5-df6d-4881-a67b-824efb170b67',
      headers: { authorization: 'Bearer valid-token' },
    });

    expect(response.statusCode).toBe(404);
    expect(response.json()).toMatchObject({
      success: false,
      error: { code: 'NOT_FOUND' },
    });
  });

  it('replays an account create with the same ID as an idempotent update', async () => {
    const accountId = 'aa5c06d5-df6d-4881-a67b-824efb170b67';
    const account = {
      id: accountId,
      userId: 'user-123',
      name: 'Cash',
      type: 'CASH',
      initialBalanceMinor: '2500',
      currencyCode: 'USD',
      bankName: null,
      createdAt: '2025-01-01T00:00:00.000Z',
      updatedAt: '2025-01-01T00:00:00.000Z',
      transactions_on_account: [],
    };
    sql.getAccount.mockResolvedValue({ data: { account } });
    sql.updateAccount.mockResolvedValue({
      data: { account_update: { id: accountId } },
    });

    const response = await app.inject({
      method: 'POST',
      url: '/v1/accounts',
      headers: { authorization: 'Bearer valid-token' },
      payload: {
        id: accountId,
        name: 'Cash',
        type: 'CASH',
        initialBalanceMinor: 2500,
        currencyCode: 'USD',
        bankName: null,
      },
    });

    expect(response.statusCode).toBe(200);
    expect(response.json()).toMatchObject({
      success: true,
      data: { id: accountId, initialBalanceMinor: '2500' },
    });
    expect(sql.updateAccount).toHaveBeenCalledOnce();
    expect(sql.insertAccount).not.toHaveBeenCalled();
  });

  it('accepts transactions for categories with a legacy restricted type', async () => {
    const accountId = 'aa5c06d5-df6d-4881-a67b-824efb170b67';
    const categoryId = '5ba4a830-9b3b-42f3-987d-6a5fffd188be';
    const transactionId = 'a0f4e3e1-9c2a-4daf-a3b6-ae0c47e13f85';
    const transaction = {
      id: transactionId,
      accountId,
      categoryId,
      type: 'INCOME',
      amountMinor: '2500',
      date: '2025-01-01T12:00:00.000Z',
      description: 'Refund',
      createdAt: '2025-01-01T12:00:00.000Z',
      updatedAt: '2025-01-01T12:00:00.000Z',
      account: { id: accountId, userId: 'user-123', name: 'Cash' },
      category: {
        id: categoryId,
        userId: 'user-123',
        name: 'Food',
        type: 'EXPENSE',
      },
    };
    sql.getAccount.mockResolvedValue({
      data: { account: { id: accountId, userId: 'user-123' } },
    });
    sql.getCategory.mockResolvedValue({
      data: {
        category: {
          id: categoryId,
          userId: 'user-123',
          type: 'EXPENSE',
        },
      },
    });
    sql.insertTransaction.mockResolvedValue({
      data: { transaction_insert: { id: transactionId } },
    });
    sql.getTransaction
      .mockResolvedValueOnce({ data: { transaction: null } })
      .mockResolvedValueOnce({ data: { transaction } });
    sql.listBudgets.mockResolvedValue({ data: { budgets: [] } });

    const response = await app.inject({
      method: 'POST',
      url: '/v1/transactions',
      headers: { authorization: 'Bearer valid-token' },
      payload: {
        id: transactionId,
        accountId,
        categoryId,
        type: 'INCOME',
        amountMinor: 2500,
        date: '2025-01-01T12:00:00.000Z',
        description: 'Refund',
      },
    });

    expect(response.statusCode).toBe(201);
    expect(response.json()).toMatchObject({
      success: true,
      data: { id: transactionId, type: 'INCOME', amountMinor: '2500' },
    });
    expect(sql.insertTransaction).toHaveBeenCalledOnce();
  });
});
