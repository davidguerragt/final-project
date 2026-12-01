import type {
  Budget,
  BudgetPeriod,
  Prisma,
  PrismaClient,
} from '../../generated/prisma/client';

type BudgetDataClient = Pick<
  Prisma.TransactionClient,
  'budget' | 'transaction' | 'notification' | 'user'
>;

export interface PeriodRange {
  start: Date;
  end: Date;
}

export function budgetPeriodRange(
  period: BudgetPeriod,
  date: Date,
): PeriodRange {
  switch (period) {
    case 'WEEKLY': {
      const start = new Date(date);
      start.setUTCHours(0, 0, 0, 0);
      start.setUTCDate(start.getUTCDate() - ((start.getUTCDay() + 6) % 7));
      return {
        start,
        end: new Date(start.getTime() + 7 * 24 * 60 * 60 * 1000),
      };
    }
    case 'MONTHLY':
      return {
        start: new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth())),
        end: new Date(Date.UTC(date.getUTCFullYear(), date.getUTCMonth() + 1)),
      };
    case 'YEARLY':
      return {
        start: new Date(Date.UTC(date.getUTCFullYear(), 0, 1)),
        end: new Date(Date.UTC(date.getUTCFullYear() + 1, 0, 1)),
      };
  }
}

export async function getBudgetSpent(
  prisma: Pick<PrismaClient, 'transaction'>,
  budget: Pick<Budget, 'categoryId' | 'period' | 'userId'>,
  date: Date,
): Promise<bigint> {
  const { start, end } = budgetPeriodRange(budget.period, date);
  const result = await prisma.transaction.aggregate({
    where: {
      categoryId: budget.categoryId,
      type: 'EXPENSE',
      date: { gte: start, lt: end },
      account: { userId: budget.userId },
    },
    _sum: { amountMinor: true },
  });
  return result._sum.amountMinor ?? 0n;
}

export async function createBudgetAlerts(
  prisma: BudgetDataClient,
  userId: string,
  date: Date,
): Promise<void> {
  const budgets = await prisma.budget.findMany({
    where: { userId },
    include: { category: { select: { name: true } } },
  });
  if (budgets.length === 0) return;

  const user = await prisma.user.findUnique({
    where: { id: userId },
    select: { profile: { select: { language: true } } },
  });
  const language = user?.profile?.language ?? 'en';

  for (const budget of budgets) {
    const spent = await getBudgetSpent(prisma, budget, date);
    if (spent < budget.limitMinor) continue;

    const { start } = budgetPeriodRange(budget.period, date);
    const dedupeKey = `budget:${budget.id}:${start.toISOString()}`;
    const isSpanish = language === 'es';
    await prisma.notification.upsert({
      where: { dedupeKey },
      create: {
        userId,
        type: 'BUDGET_LIMIT_REACHED',
        title: isSpanish ? 'Límite de presupuesto alcanzado' : 'Budget limit reached',
        body: isSpanish
          ? `El gasto en ${budget.category.name} alcanzó el límite configurado.`
          : `Spending in ${budget.category.name} reached its configured limit.`,
        metadata: {
          budgetId: budget.id,
          categoryId: budget.categoryId,
          periodStart: start.toISOString(),
          spentMinorUnits: spent.toString(),
          limitMinorUnits: budget.limitMinor.toString(),
        },
        dedupeKey,
      },
      update: {
        body: isSpanish
          ? `El gasto en ${budget.category.name} alcanzó el límite configurado.`
          : `Spending in ${budget.category.name} reached its configured limit.`,
        metadata: {
          budgetId: budget.id,
          categoryId: budget.categoryId,
          periodStart: start.toISOString(),
          spentMinorUnits: spent.toString(),
          limitMinorUnits: budget.limitMinor.toString(),
        },
        readAt: null,
      },
    });
  }
}
