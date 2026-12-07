import { randomUUID } from 'node:crypto';
import type { DataConnect } from 'firebase-admin/data-connect';
import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

import {
  BudgetPeriod as SqlBudgetPeriod,
  deleteBudget,
  getBudget,
  getCategory,
  insertBudget,
  listBudgets,
  updateBudget,
} from '@optio/sql-connect-admin';
import type { AuthGateway } from '../../shared/auth';
import { principalOf } from '../../shared/auth';
import { ApiError } from '../../shared/errors';
import { createServiceApp, parse, sendSuccess } from '../../shared/http';
import {
  budgetPeriodSchema,
  positiveMinorUnitsSchema,
  uuidSchema,
} from '../../shared/schemas';
import { ensureUserRecord } from '../../shared/users';
import { createBudgetAlerts, getBudgetSpent } from './alerts';

const budgetInputSchema = z
  .object({
    id: uuidSchema.optional(),
    categoryId: uuidSchema,
    limitMinor: positiveMinorUnitsSchema,
    period: budgetPeriodSchema,
  })
  .strict();

const budgetPatchSchema = budgetInputSchema
  .omit({ id: true })
  .partial()
  .refine(
  (value) => Object.keys(value).length > 0,
  'Provide at least one budget field.',
);

const idParamsSchema = z.object({ id: uuidSchema });
const queryLimit = 1000;

export function createBudgetServiceApp(
  dc: DataConnect,
  authGateway: AuthGateway,
): FastifyInstance {
  const app = createServiceApp(authGateway);

  app.get('/v1/budgets', async (request, reply) => {
    const principal = principalOf(request);
    await ensureUserRecord(dc, principal);
    const { data } = await listBudgets(dc, {
      userId: principal.uid,
      limit: queryLimit,
    });
    const results = await Promise.all(
      data.budgets.map((budget) => serializeBudget(dc, budget, new Date())),
    );
    return sendSuccess(reply, results);
  });

  app.post('/v1/budgets', async (request, reply) => {
    const principal = principalOf(request);
    const input = parse(budgetInputSchema, request.body);
    const id = input.id ?? randomUUID();
    await ensureUserRecord(dc, principal);
    await ensureCategoryBelongsToUser(dc, input.categoryId, principal.uid);

    const existing = input.id === undefined
      ? null
      : (await getBudget(dc, { id })).data.budget;
    if (existing !== undefined && existing !== null) {
      if (existing.userId !== principal.uid) {
        throw new ApiError(404, 'NOT_FOUND', 'Budget not found.');
      }
      await updateBudget(dc, {
        id,
        categoryId: input.categoryId,
        limitMinor: String(input.limitMinor),
        period: input.period as SqlBudgetPeriod,
        now: new Date().toISOString(),
      });
      const now = new Date();
      await createBudgetAlerts(dc, principal.uid, now);
      return sendSuccess(
        reply,
        await serializeBudget(dc, await loadBudget(dc, id), now),
      );
    }

    const { data } = await insertBudget(dc, {
      id,
      userId: principal.uid,
      categoryId: input.categoryId,
      limitMinor: String(input.limitMinor),
      period: input.period as SqlBudgetPeriod,
    });
    const now = new Date();
    await createBudgetAlerts(dc, principal.uid, now);
    return sendSuccess(
      reply,
      await serializeBudget(
        dc,
        await loadBudget(dc, data.budget_insert.id),
        now,
      ),
      201,
    );
  });

  app.patch('/v1/budgets/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const input = parse(budgetPatchSchema, request.body);
    const existing = await loadBudget(dc, id);
    if (existing.userId !== principal.uid) {
      throw new ApiError(404, 'NOT_FOUND', 'Budget not found.');
    }
    if (input.categoryId !== undefined) {
      await ensureCategoryBelongsToUser(dc, input.categoryId, principal.uid);
    }
    await updateBudget(dc, {
      id,
      categoryId: input.categoryId ?? existing.categoryId,
      limitMinor: String(input.limitMinor ?? existing.limitMinor),
      period: (input.period ?? existing.period) as SqlBudgetPeriod,
      now: new Date().toISOString(),
    });
    const now = new Date();
    await createBudgetAlerts(dc, principal.uid, now);
    return sendSuccess(
      reply,
      await serializeBudget(dc, await loadBudget(dc, id), now),
    );
  });

  app.delete('/v1/budgets/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const budget = await loadBudget(dc, id);
    if (budget.userId !== principal.uid) {
      throw new ApiError(404, 'NOT_FOUND', 'Budget not found.');
    }
    await deleteBudget(dc, { id });
    return sendSuccess(reply, { deleted: true });
  });

  return app;
}

async function ensureCategoryBelongsToUser(
  dc: DataConnect,
  categoryId: string,
  userId: string,
): Promise<void> {
  const { data } = await getCategory(dc, { id: categoryId });
  if (data.category?.userId !== userId) {
    throw new ApiError(404, 'CATEGORY_NOT_FOUND', 'The category was not found.');
  }
}

async function loadBudget(dc: DataConnect, id: string) {
  const { data } = await getBudget(dc, { id });
  if (data.budget === undefined || data.budget === null) {
    throw new ApiError(404, 'NOT_FOUND', 'Budget not found.');
  }
  return data.budget;
}

async function serializeBudget(
  dc: DataConnect,
  budget: {
    id: string;
    userId: string;
    categoryId: string;
    limitMinor: string;
    period: 'WEEKLY' | 'MONTHLY' | 'YEARLY';
    createdAt: string;
    updatedAt: string;
    category: { name: string };
  },
  date: Date,
) {
  const limitMinor = BigInt(budget.limitMinor);
  const spentMinor = await getBudgetSpent(dc, budget, date);
  return {
    id: budget.id,
    userId: budget.userId,
    categoryId: budget.categoryId,
    limitMinor: limitMinor.toString(),
    period: budget.period,
    createdAt: budget.createdAt,
    updatedAt: budget.updatedAt,
    spentMinor: spentMinor.toString(),
    remainingMinor: (limitMinor - spentMinor).toString(),
    progress: Math.min(Number(spentMinor) / Number(limitMinor), 1),
    categoryName: budget.category.name,
    isOverLimit: spentMinor > limitMinor,
  };
}
