import type { Budget, PrismaClient } from '../../generated/prisma/client';
import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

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
    categoryId: uuidSchema,
    limitMinor: positiveMinorUnitsSchema,
    period: budgetPeriodSchema,
  })
  .strict();

const budgetPatchSchema = budgetInputSchema.partial().refine(
  (value) => Object.keys(value).length > 0,
  'Provide at least one budget field.',
);

const idParamsSchema = z.object({ id: uuidSchema });

export function createBudgetServiceApp(
  prisma: PrismaClient,
  authGateway: AuthGateway,
): FastifyInstance {
  const app = createServiceApp(authGateway);

  app.get('/v1/budgets', async (request, reply) => {
    const principal = principalOf(request);
    await ensureUserRecord(prisma, principal);
    const budgets = await prisma.budget.findMany({
      where: { userId: principal.uid },
      include: { category: { select: { name: true } } },
      orderBy: { createdAt: 'asc' },
    });
    const results = await Promise.all(
      budgets.map((budget) => serializeBudget(prisma, budget, new Date())),
    );
    return sendSuccess(reply, results);
  });

  app.post('/v1/budgets', async (request, reply) => {
    const principal = principalOf(request);
    const input = parse(budgetInputSchema, request.body);
    await ensureUserRecord(prisma, principal);
    await ensureCategoryBelongsToUser(prisma, input.categoryId, principal.uid);

    const budget = await prisma.budget.create({
      data: {
        userId: principal.uid,
        categoryId: input.categoryId,
        limitMinor: BigInt(input.limitMinor),
        period: input.period,
      },
      include: { category: { select: { name: true } } },
    });
    await createBudgetAlerts(prisma, principal.uid, new Date());
    return sendSuccess(
      reply,
      await serializeBudget(prisma, budget, new Date()),
      201,
    );
  });

  app.patch('/v1/budgets/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const input = parse(budgetPatchSchema, request.body);
    const existing = await prisma.budget.findFirst({
      where: { id, userId: principal.uid },
    });
    if (existing === null) {
      throw new ApiError(404, 'NOT_FOUND', 'Budget not found.');
    }
    if (input.categoryId !== undefined) {
      await ensureCategoryBelongsToUser(
        prisma,
        input.categoryId,
        principal.uid,
      );
    }
    const budget = await prisma.budget.update({
      where: { id },
      data: {
        ...(input.categoryId === undefined
          ? {}
          : { categoryId: input.categoryId }),
        ...(input.limitMinor === undefined
          ? {}
          : { limitMinor: BigInt(input.limitMinor) }),
        ...(input.period === undefined ? {} : { period: input.period }),
      },
      include: { category: { select: { name: true } } },
    });
    await createBudgetAlerts(prisma, principal.uid, new Date());
    return sendSuccess(
      reply,
      await serializeBudget(prisma, budget, new Date()),
    );
  });

  app.delete('/v1/budgets/:id', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const budget = await prisma.budget.findFirst({
      where: { id, userId: principal.uid },
      select: { id: true },
    });
    if (budget === null) {
      throw new ApiError(404, 'NOT_FOUND', 'Budget not found.');
    }
    await prisma.budget.delete({ where: { id } });
    return sendSuccess(reply, { deleted: true });
  });

  return app;
}

async function ensureCategoryBelongsToUser(
  prisma: PrismaClient,
  categoryId: string,
  userId: string,
): Promise<void> {
  const category = await prisma.category.findFirst({
    where: { id: categoryId, userId },
    select: { id: true },
  });
  if (category === null) {
    throw new ApiError(404, 'CATEGORY_NOT_FOUND', 'The category was not found.');
  }
}

async function serializeBudget(
  prisma: PrismaClient,
  budget: Budget & { category: { name: string } },
  date: Date,
) {
  const spentMinor = await getBudgetSpent(prisma, budget, date);
  const { category, ...data } = budget;
  return {
    ...data,
    limitMinor: budget.limitMinor.toString(),
    spentMinor: spentMinor.toString(),
    remainingMinor: (budget.limitMinor - spentMinor).toString(),
    progress: Math.min(Number(spentMinor) / Number(budget.limitMinor), 1),
    categoryName: category.name,
    isOverLimit: spentMinor > budget.limitMinor,
  };
}
