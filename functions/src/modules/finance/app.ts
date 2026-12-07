import { randomUUID } from 'node:crypto';
import type { DataConnect } from 'firebase-admin/data-connect';
import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

import {
  AccountType as SqlAccountType,
  CategoryType as SqlCategoryType,
  TransactionType as SqlTransactionType,
  deleteAccount,
  deleteCategory,
  deleteTransaction,
  getAccount,
  getCategory,
  getTransaction,
  insertAccount,
  insertCategory,
  insertTransaction,
  listAccounts,
  listBudgetTransactions,
  listBudgets,
  listCategories,
  listTransactions,
  updateAccount,
  updateCategory,
  updateTransaction,
} from '@optio/sql-connect-admin';
import type { ListTransactionsData } from '@optio/sql-connect-admin';
import type { AuthGateway } from '../../shared/auth';
import { principalOf } from '../../shared/auth';
import { ApiError } from '../../shared/errors';
import { createServiceApp, parse, sendSuccess } from '../../shared/http';
import {
  accountTypeSchema,
  categoryTypeSchema,
  currencyCodeSchema,
  isoDateSchema,
  nonNegativeMinorUnitsSchema,
  positiveMinorUnitsSchema,
  transactionTypeSchema,
  uuidSchema,
} from '../../shared/schemas';
import { ensureUserRecord } from '../../shared/users';
import { createBudgetAlerts } from '../budgets/alerts';

const accountInputSchema = z
  .object({
    id: uuidSchema.optional(),
    name: z.string().trim().min(1).max(100),
    type: accountTypeSchema,
    initialBalanceMinor: nonNegativeMinorUnitsSchema.default(0),
    currencyCode: currencyCodeSchema.default('USD'),
    bankName: z.string().trim().max(100).nullable().optional(),
  })
  .strict();

const accountPatchSchema = accountInputSchema.omit({ id: true }).partial().refine(
  (value) => Object.keys(value).length > 0,
  'Provide at least one account field.',
);

const categoryInputSchema = z
  .object({
    id: uuidSchema.optional(),
    name: z.string().trim().min(1).max(80),
    description: z.string().trim().max(200).default(''),
    type: categoryTypeSchema.default('BOTH'),
  })
  .strict();

const categoryPatchSchema = categoryInputSchema
  .omit({ id: true })
  .partial()
  .refine(
  (value) => Object.keys(value).length > 0,
  'Provide at least one category field.',
);

const transactionInputSchema = z
  .object({
    id: uuidSchema.optional(),
    accountId: uuidSchema,
    categoryId: uuidSchema,
    type: transactionTypeSchema,
    amountMinor: positiveMinorUnitsSchema,
    date: isoDateSchema,
    description: z.string().trim().max(500).default(''),
  })
  .strict();

const transactionPatchSchema = transactionInputSchema
  .omit({ id: true })
  .partial()
  .refine((value) => Object.keys(value).length > 0, 'Provide transaction fields.');

const transactionQuerySchema = z
  .object({
    accountId: uuidSchema.optional(),
    categoryId: uuidSchema.optional(),
    from: isoDateSchema.optional(),
    to: isoDateSchema.optional(),
  })
  .refine(
    ({ from, to }) => from === undefined || to === undefined || from <= to,
    'The start date must not be after the end date.',
  );

const idParamsSchema = z.object({ id: uuidSchema });
const queryLimit = 1000;

export function createFinanceServiceApp(
  dc: DataConnect,
  authGateway: AuthGateway,
): FastifyInstance {
  const app = createServiceApp(authGateway);

  app.get('/v1/accounts', async (request, reply) => {
    const principal = principalOf(request);
    await ensureUserRecord(dc, principal);
    const { data } = await listAccounts(dc, {
      userId: principal.uid,
      limit: queryLimit,
    });
    return sendSuccess(reply, data.accounts.map(serializeAccount));
  });

  app.post('/v1/accounts', async (request, reply) => {
    const principal = principalOf(request);
    const input = parse(accountInputSchema, request.body);
    const id = input.id ?? randomUUID();
    await ensureUserRecord(dc, principal);
    const existing = input.id === undefined
      ? null
      : (await getAccount(dc, { id })).data.account;
    if (existing !== undefined && existing !== null) {
      if (existing.userId !== principal.uid) {
        throw new ApiError(404, 'NOT_FOUND', 'Account not found.');
      }
      await updateAccount(dc, {
        id,
        name: input.name,
        type: input.type as SqlAccountType,
        initialBalanceMinor: String(input.initialBalanceMinor),
        currencyCode: input.currencyCode,
        bankName: input.bankName,
        now: new Date().toISOString(),
      });
      return sendSuccess(
        reply,
        serializeAccount(await loadAccount(dc, id)),
      );
    }
    const { data } = await insertAccount(dc, {
      id,
      userId: principal.uid,
      name: input.name,
      type: input.type as SqlAccountType,
      initialBalanceMinor: String(input.initialBalanceMinor),
      currencyCode: input.currencyCode,
      bankName: input.bankName,
    });
    const account = await loadAccount(dc, data.account_insert.id);
    return sendSuccess(reply, serializeAccount(account), 201);
  });

  app.get('/v1/accounts/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const account = await loadAccount(dc, id);
    if (account.userId !== principal.uid) {
      throw new ApiError(404, 'NOT_FOUND', 'Account not found.');
    }
    return sendSuccess(reply, serializeAccount(account));
  });

  app.patch('/v1/accounts/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const input = parse(accountPatchSchema, request.body);
    const account = await loadAccount(dc, id);
    if (account.userId !== principal.uid) {
      throw new ApiError(404, 'NOT_FOUND', 'Account not found.');
    }
    if (
      Object.hasOwn(input, 'initialBalanceMinor') &&
      account.transactions_on_account.length > 0
    ) {
      throw new ApiError(
        409,
        'ACCOUNT_HAS_TRANSACTIONS',
        'The opening balance cannot be changed after transactions are recorded.',
      );
    }

    await updateAccount(dc, {
      id,
      name: input.name ?? account.name,
      type: (input.type ?? account.type) as SqlAccountType,
      initialBalanceMinor: String(
        input.initialBalanceMinor ?? account.initialBalanceMinor,
      ),
      currencyCode: input.currencyCode ?? account.currencyCode,
      bankName:
        input.bankName === undefined ? account.bankName : input.bankName,
      now: new Date().toISOString(),
    });
    return sendSuccess(reply, serializeAccount(await loadAccount(dc, id)));
  });

  app.delete('/v1/accounts/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const account = await loadAccount(dc, id);
    if (account.userId !== principal.uid) {
      throw new ApiError(404, 'NOT_FOUND', 'Account not found.');
    }
    if (account.transactions_on_account.length > 0) {
      throw new ApiError(
        409,
        'ACCOUNT_IN_USE',
        'Delete the account transactions before deleting the account.',
      );
    }
    await deleteAccount(dc, { id });
    return sendSuccess(reply, { deleted: true });
  });

  app.get('/v1/categories', async (request, reply) => {
    const principal = principalOf(request);
    await ensureUserRecord(dc, principal);
    const { data } = await listCategories(dc, {
      userId: principal.uid,
      limit: queryLimit,
    });
    return sendSuccess(reply, data.categories);
  });

  app.post('/v1/categories', async (request, reply) => {
    const principal = principalOf(request);
    const input = parse(categoryInputSchema, request.body);
    const id = input.id ?? randomUUID();
    await ensureUserRecord(dc, principal);
    const existing = input.id === undefined
      ? null
      : (await getCategory(dc, { id })).data.category;
    if (existing !== undefined && existing !== null) {
      if (existing.userId !== principal.uid) {
        throw new ApiError(404, 'NOT_FOUND', 'Category not found.');
      }
      await updateCategory(dc, {
        id,
        name: input.name,
        description: input.description,
        type: input.type as SqlCategoryType,
        now: new Date().toISOString(),
      });
      return sendSuccess(reply, await loadCategory(dc, id));
    }
    const { data } = await insertCategory(dc, {
      id,
      userId: principal.uid,
      name: input.name,
      description: input.description,
      type: input.type as SqlCategoryType,
    });
    const category = await loadCategory(dc, data.category_insert.id);
    return sendSuccess(reply, category, 201);
  });

  app.patch('/v1/categories/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const input = parse(categoryPatchSchema, request.body);
    const category = await loadCategory(dc, id);
    if (category.userId !== principal.uid) {
      throw new ApiError(404, 'NOT_FOUND', 'Category not found.');
    }
    await updateCategory(dc, {
      id,
      name: input.name ?? category.name,
      description: input.description ?? category.description,
      type: (input.type ?? category.type) as SqlCategoryType,
      now: new Date().toISOString(),
    });
    return sendSuccess(reply, await loadCategory(dc, id));
  });

  app.delete('/v1/categories/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const category = await loadCategory(dc, id);
    if (category.userId !== principal.uid) {
      throw new ApiError(404, 'NOT_FOUND', 'Category not found.');
    }
    const [transactions, { data: budgetData }] = await Promise.all([
      listTransactions(dc, { userId: principal.uid, limit: queryLimit }),
      listBudgets(dc, { userId: principal.uid, limit: queryLimit }),
    ]);
    if (
      transactions.data.transactions.some((item) => item.categoryId === id) ||
      budgetData.budgets.some((item) => item.categoryId === id)
    ) {
      throw new ApiError(
        409,
        'CATEGORY_IN_USE',
        'Delete the category transactions and budgets before deleting it.',
      );
    }
    await deleteCategory(dc, { id });
    return sendSuccess(reply, { deleted: true });
  });

  app.get('/v1/transactions', async (request, reply) => {
    const principal = principalOf(request);
    const filters = parse(transactionQuerySchema, request.query);
    const conditions = [
      `account: { userId: { eq: ${JSON.stringify(principal.uid)} } }`,
    ];
    if (filters.accountId !== undefined) {
      conditions.push(
        `accountId: { eq: ${JSON.stringify(filters.accountId)} }`,
      );
    }
    if (filters.categoryId !== undefined) {
      conditions.push(
        `categoryId: { eq: ${JSON.stringify(filters.categoryId)} }`,
      );
    }
    if (filters.from !== undefined) {
      conditions.push(
        `date: { ge: ${JSON.stringify(filters.from.toISOString())} }`,
      );
    }
    if (filters.to !== undefined) {
      conditions.push(
        `date: { le: ${JSON.stringify(filters.to.toISOString())} }`,
      );
    }
    const conditionList = conditions.map((condition) => `{ ${condition} }`).join(', ');
    const query = `query OwnedTransactions { transactions(where: { _and: [${conditionList}] }, orderBy: [{ date: DESC }], limit: ${queryLimit}) { id accountId categoryId type amountMinor date description createdAt updatedAt account { id userId name } category { id userId name type } } }`;
    const { data } = await dc.executeGraphqlRead<
      { transactions: ListTransactionsData['transactions'] },
      Record<string, never>
    >(query);
    return sendSuccess(reply, data.transactions.map(serializeTransaction));
  });

  app.post('/v1/transactions', async (request, reply) => {
    const principal = principalOf(request);
    const input = parse(transactionInputSchema, request.body);
    const id = input.id ?? randomUUID();
    await ensureUserRecord(dc, principal);
    await validateTransactionReferences(dc, principal.uid, input);
    const existing = input.id === undefined
      ? null
      : (await getTransaction(dc, { id })).data.transaction;
    if (existing !== undefined && existing !== null) {
      if (existing.account.userId !== principal.uid) {
        throw new ApiError(404, 'NOT_FOUND', 'Transaction not found.');
      }
      await updateTransaction(dc, {
        id,
        accountId: input.accountId,
        categoryId: input.categoryId,
        type: input.type as SqlTransactionType,
        amountMinor: String(input.amountMinor),
        date: input.date.toISOString(),
        description: input.description,
        now: new Date().toISOString(),
      });
      await createBudgetAlerts(dc, principal.uid, input.date);
      return sendSuccess(
        reply,
        serializeTransaction(await loadTransaction(dc, id)),
      );
    }
    const { data } = await insertTransaction(dc, {
      id,
      accountId: input.accountId,
      categoryId: input.categoryId,
      type: input.type as SqlTransactionType,
      amountMinor: String(input.amountMinor),
      date: input.date.toISOString(),
      description: input.description,
    });
    await createBudgetAlerts(dc, principal.uid, input.date);
    return sendSuccess(
      reply,
      serializeTransaction(await loadTransaction(dc, data.transaction_insert.id)),
      201,
    );
  });

  app.patch('/v1/transactions/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const input = parse(transactionPatchSchema, request.body);
    const existing = await loadTransaction(dc, id);
    if (existing.account.userId !== principal.uid) {
      throw new ApiError(404, 'NOT_FOUND', 'Transaction not found.');
    }
    const next = {
      accountId: input.accountId ?? existing.accountId,
      categoryId: input.categoryId ?? existing.categoryId,
      type: input.type ?? existing.type,
      amountMinor:
        input.amountMinor === undefined
          ? existing.amountMinor
          : String(input.amountMinor),
      date: input.date ?? new Date(existing.date),
      description: input.description ?? existing.description,
    };
    await validateTransactionReferences(dc, principal.uid, next);
    await updateTransaction(dc, {
      id,
      ...next,
      type: next.type as SqlTransactionType,
      date: next.date.toISOString(),
      now: new Date().toISOString(),
    });
    await createBudgetAlerts(dc, principal.uid, next.date);
    return sendSuccess(
      reply,
      serializeTransaction(await loadTransaction(dc, id)),
    );
  });

  app.delete('/v1/transactions/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const transaction = await loadTransaction(dc, id);
    if (transaction.account.userId !== principal.uid) {
      throw new ApiError(404, 'NOT_FOUND', 'Transaction not found.');
    }
    await deleteTransaction(dc, { id });
    return sendSuccess(reply, { deleted: true });
  });

  return app;
}

async function validateTransactionReferences(
  dc: DataConnect,
  userId: string,
  input: {
    accountId: string;
    categoryId: string;
    type: 'INCOME' | 'EXPENSE';
  },
): Promise<void> {
  const [accountData, categoryData] = await Promise.all([
    getAccount(dc, { id: input.accountId }),
    getCategory(dc, { id: input.categoryId }),
  ]);
  const account = accountData.data.account;
  const category = categoryData.data.category;
  if (account === undefined || account === null || account.userId !== userId) {
    throw new ApiError(404, 'ACCOUNT_NOT_FOUND', 'The account was not found.');
  }
  if (category === undefined || category === null || category.userId !== userId) {
    throw new ApiError(404, 'CATEGORY_NOT_FOUND', 'The category was not found.');
  }
  if (category.type !== 'BOTH' && category.type !== input.type) {
    throw new ApiError(
      400,
      'CATEGORY_TYPE_MISMATCH',
      'The category does not support this transaction type.',
    );
  }
}

async function loadAccount(dc: DataConnect, id: string) {
  const { data } = await getAccount(dc, { id });
  if (data.account === undefined || data.account === null) {
    throw new ApiError(404, 'NOT_FOUND', 'Account not found.');
  }
  return data.account;
}

async function loadCategory(dc: DataConnect, id: string) {
  const { data } = await getCategory(dc, { id });
  if (data.category === undefined || data.category === null) {
    throw new ApiError(404, 'NOT_FOUND', 'Category not found.');
  }
  return data.category;
}

async function loadTransaction(dc: DataConnect, id: string) {
  const { data } = await getTransaction(dc, { id });
  if (data.transaction === undefined || data.transaction === null) {
    throw new ApiError(404, 'NOT_FOUND', 'Transaction not found.');
  }
  return data.transaction;
}

function serializeAccount(account: {
  id: string;
  userId: string;
  name: string;
  type: 'CASH' | 'BANK';
  initialBalanceMinor: string;
  currencyCode: string;
  bankName?: string | null;
  createdAt: string;
  updatedAt: string;
  transactions_on_account: { type: 'INCOME' | 'EXPENSE'; amountMinor: string }[];
}) {
  const initialBalance = BigInt(account.initialBalanceMinor);
  const balance = account.transactions_on_account.reduce(
    (total, transaction) =>
      total +
      (transaction.type === 'INCOME'
        ? BigInt(transaction.amountMinor)
        : -BigInt(transaction.amountMinor)),
    initialBalance,
  );
  const { transactions_on_account: _transactions, ...data } = account;
  return {
    ...data,
    bankName: account.bankName ?? null,
    initialBalanceMinor: initialBalance.toString(),
    balanceMinor: balance.toString(),
  };
}

function serializeTransaction<T extends { amountMinor: string }>(
  transaction: T,
) {
  return {
    ...transaction,
    amountMinor: BigInt(transaction.amountMinor).toString(),
  };
}
