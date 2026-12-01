import type { PrismaClient } from '../../generated/prisma/client';
import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

import type { AuthGateway } from '../../shared/auth';
import { principalOf } from '../../shared/auth';
import { ApiError } from '../../shared/errors';
import {
  createServiceApp,
  parse,
  sendSuccess,
} from '../../shared/http';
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
    name: z.string().trim().min(1).max(100),
    type: accountTypeSchema,
    initialBalanceMinor: nonNegativeMinorUnitsSchema.default(0),
    currencyCode: currencyCodeSchema.default('USD'),
    bankName: z.string().trim().max(100).nullable().optional(),
  })
  .strict();

const accountPatchSchema = accountInputSchema.partial().refine(
  (value) => Object.keys(value).length > 0,
  'Provide at least one account field.',
);

const categoryInputSchema = z
  .object({
    name: z.string().trim().min(1).max(80),
    type: categoryTypeSchema.default('BOTH'),
  })
  .strict();

const categoryPatchSchema = categoryInputSchema.partial().refine(
  (value) => Object.keys(value).length > 0,
  'Provide at least one category field.',
);

const transactionInputSchema = z
  .object({
    accountId: uuidSchema,
    categoryId: uuidSchema,
    type: transactionTypeSchema,
    amountMinor: positiveMinorUnitsSchema,
    date: isoDateSchema,
    description: z.string().trim().max(500).default(''),
  })
  .strict();

const transactionPatchSchema = transactionInputSchema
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

export function createFinanceServiceApp(
  prisma: PrismaClient,
  authGateway: AuthGateway,
): FastifyInstance {
  const app = createServiceApp(authGateway);

  app.get('/v1/accounts', async (request, reply) => {
    const principal = principalOf(request);
    await ensureUserRecord(prisma, principal);
    const accounts = await prisma.account.findMany({
      where: { userId: principal.uid },
      orderBy: { createdAt: 'asc' },
      include: { transactions: { select: { type: true, amountMinor: true } } },
    });
    return sendSuccess(reply, accounts.map(serializeAccount));
  });

  app.post('/v1/accounts', async (request, reply) => {
    const principal = principalOf(request);
    const input = parse(accountInputSchema, request.body);
    await ensureUserRecord(prisma, principal);
    const account = await prisma.account.create({
      data: {
        userId: principal.uid,
        ...input,
        initialBalanceMinor: BigInt(input.initialBalanceMinor),
      },
    });
    return sendSuccess(reply, serializeAccount(account), 201);
  });

  app.get('/v1/accounts/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const account = await prisma.account.findFirst({
      where: { id, userId: principal.uid },
      include: { transactions: { select: { type: true, amountMinor: true } } },
    });
    if (account === null) throw new ApiError(404, 'NOT_FOUND', 'Account not found.');
    return sendSuccess(reply, serializeAccount(account));
  });

  app.patch('/v1/accounts/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const input = parse(accountPatchSchema, request.body);
    const account = await prisma.account.findFirst({
      where: { id, userId: principal.uid },
    });
    if (account === null) throw new ApiError(404, 'NOT_FOUND', 'Account not found.');
    if (Object.hasOwn(input, 'initialBalanceMinor')) {
      const hasTransactions = await prisma.transaction.count({
        where: { accountId: id },
      });
      if (hasTransactions > 0) {
        throw new ApiError(
          409,
          'ACCOUNT_HAS_TRANSACTIONS',
          'The opening balance cannot be changed after transactions are recorded.',
        );
      }
    }

    const updated = await prisma.account.update({
      where: { id },
      data: {
        ...input,
        ...(input.initialBalanceMinor === undefined
          ? {}
          : { initialBalanceMinor: BigInt(input.initialBalanceMinor) }),
      },
      include: { transactions: { select: { type: true, amountMinor: true } } },
    });
    return sendSuccess(reply, serializeAccount(updated));
  });

  app.delete('/v1/accounts/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const account = await prisma.account.findFirst({
      where: { id, userId: principal.uid },
      select: { id: true },
    });
    if (account === null) throw new ApiError(404, 'NOT_FOUND', 'Account not found.');
    const transactions = await prisma.transaction.count({ where: { accountId: id } });
    if (transactions > 0) {
      throw new ApiError(
        409,
        'ACCOUNT_IN_USE',
        'Delete the account transactions before deleting the account.',
      );
    }
    await prisma.account.delete({ where: { id } });
    return sendSuccess(reply, { deleted: true });
  });

  app.get('/v1/categories', async (request, reply) => {
    const principal = principalOf(request);
    await ensureUserRecord(prisma, principal);
    const categories = await prisma.category.findMany({
      where: { userId: principal.uid },
      orderBy: { name: 'asc' },
    });
    return sendSuccess(reply, categories);
  });

  app.post('/v1/categories', async (request, reply) => {
    const principal = principalOf(request);
    const input = parse(categoryInputSchema, request.body);
    await ensureUserRecord(prisma, principal);
    const category = await prisma.category.create({
      data: { userId: principal.uid, ...input },
    });
    return sendSuccess(reply, category, 201);
  });

  app.patch('/v1/categories/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const input = parse(categoryPatchSchema, request.body);
    const category = await prisma.category.findFirst({
      where: { id, userId: principal.uid },
      select: { id: true },
    });
    if (category === null) {
      throw new ApiError(404, 'NOT_FOUND', 'Category not found.');
    }
    const updated = await prisma.category.update({ where: { id }, data: input });
    return sendSuccess(reply, updated);
  });

  app.delete('/v1/categories/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const category = await prisma.category.findFirst({
      where: { id, userId: principal.uid },
      select: { id: true },
    });
    if (category === null) {
      throw new ApiError(404, 'NOT_FOUND', 'Category not found.');
    }
    const [transactions, budgets] = await Promise.all([
      prisma.transaction.count({ where: { categoryId: id } }),
      prisma.budget.count({ where: { categoryId: id, userId: principal.uid } }),
    ]);
    if (transactions > 0 || budgets > 0) {
      throw new ApiError(
        409,
        'CATEGORY_IN_USE',
        'Delete the category transactions and budgets before deleting it.',
      );
    }
    await prisma.category.delete({ where: { id } });
    return sendSuccess(reply, { deleted: true });
  });

  app.get('/v1/transactions', async (request, reply) => {
    const principal = principalOf(request);
    const filters = parse(transactionQuerySchema, request.query);
    const transactions = await prisma.transaction.findMany({
      where: {
        account: { userId: principal.uid },
        ...(filters.accountId === undefined
          ? {}
          : { accountId: filters.accountId }),
        ...(filters.categoryId === undefined
          ? {}
          : { categoryId: filters.categoryId }),
        ...(filters.from === undefined && filters.to === undefined
          ? {}
          : {
              date: {
                ...(filters.from === undefined ? {} : { gte: filters.from }),
                ...(filters.to === undefined ? {} : { lte: filters.to }),
              },
            }),
      },
      include: {
        account: { select: { name: true } },
        category: { select: { name: true } },
      },
      orderBy: { date: 'desc' },
      take: 500,
    });
    return sendSuccess(reply, transactions.map(serializeTransaction));
  });

  app.post('/v1/transactions', async (request, reply) => {
    const principal = principalOf(request);
    const input = parse(transactionInputSchema, request.body);
    await ensureUserRecord(prisma, principal);
    await validateTransactionReferences(prisma, principal.uid, input);

    const transaction = await prisma.$transaction(async (database) => {
      const created = await database.transaction.create({
        data: {
          ...input,
          amountMinor: BigInt(input.amountMinor),
        },
        include: {
          account: { select: { name: true } },
          category: { select: { name: true } },
        },
      });
      await createBudgetAlerts(database, principal.uid, input.date);
      return created;
    });
    return sendSuccess(reply, serializeTransaction(transaction), 201);
  });

  app.patch('/v1/transactions/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const input = parse(transactionPatchSchema, request.body);
    const existing = await prisma.transaction.findFirst({
      where: { id, account: { userId: principal.uid } },
    });
    if (existing === null) {
      throw new ApiError(404, 'NOT_FOUND', 'Transaction not found.');
    }
    const nextAccountId = input.accountId ?? existing.accountId;
    const nextCategoryId = input.categoryId ?? existing.categoryId;
    const nextType = input.type ?? existing.type;
    await validateTransactionReferences(prisma, principal.uid, {
      accountId: nextAccountId,
      categoryId: nextCategoryId,
      type: nextType,
    });

    const updated = await prisma.$transaction(async (database) => {
      const result = await database.transaction.update({
        where: { id },
        data: {
          ...input,
          ...(input.amountMinor === undefined
            ? {}
            : { amountMinor: BigInt(input.amountMinor) }),
        },
        include: {
          account: { select: { name: true } },
          category: { select: { name: true } },
        },
      });
      await createBudgetAlerts(
        database,
        principal.uid,
        input.date ?? existing.date,
      );
      return result;
    });
    return sendSuccess(reply, serializeTransaction(updated));
  });

  app.delete('/v1/transactions/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const existing = await prisma.transaction.findFirst({
      where: { id, account: { userId: principal.uid } },
      select: { id: true },
    });
    if (existing === null) {
      throw new ApiError(404, 'NOT_FOUND', 'Transaction not found.');
    }
    await prisma.transaction.delete({ where: { id } });
    return sendSuccess(reply, { deleted: true });
  });

  return app;
}

async function validateTransactionReferences(
  prisma: PrismaClient,
  userId: string,
  input: {
    accountId: string;
    categoryId: string;
    type: 'INCOME' | 'EXPENSE';
  },
): Promise<void> {
  const [account, category] = await Promise.all([
    prisma.account.findFirst({
      where: { id: input.accountId, userId },
      select: { id: true },
    }),
    prisma.category.findFirst({
      where: { id: input.categoryId, userId },
      select: { id: true, type: true },
    }),
  ]);
  if (account === null) {
    throw new ApiError(404, 'ACCOUNT_NOT_FOUND', 'The account was not found.');
  }
  if (category === null) {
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

function serializeAccount(account: {
  id: string;
  userId: string;
  name: string;
  type: 'CASH' | 'BANK';
  initialBalanceMinor: bigint;
  currencyCode: string;
  bankName: string | null;
  createdAt: Date;
  updatedAt: Date;
  transactions?: { type: 'INCOME' | 'EXPENSE'; amountMinor: bigint }[];
}) {
  const balance = (account.transactions ?? []).reduce(
    (total, transaction) =>
      total +
      (transaction.type === 'INCOME'
        ? transaction.amountMinor
        : -transaction.amountMinor),
    account.initialBalanceMinor,
  );
  const { transactions: _transactions, ...data } = account;
  return {
    ...data,
    initialBalanceMinor: account.initialBalanceMinor.toString(),
    balanceMinor: balance.toString(),
  };
}

function serializeTransaction<T extends {
  amountMinor: bigint;
  account?: { name: string };
  category?: { name: string };
}>(transaction: T) {
  return {
    ...transaction,
    amountMinor: transaction.amountMinor.toString(),
  };
}
