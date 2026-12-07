import type { DataConnect } from 'firebase-admin/data-connect';

import {
  NotificationType as SqlNotificationType,
  getNotificationByDedupeKey,
  getUser,
  insertNotification,
  listBudgetTransactions,
  listBudgets,
  updateNotificationAlert,
} from '@optio/sql-connect-admin';

export type BudgetPeriod = 'WEEKLY' | 'MONTHLY' | 'YEARLY';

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
  dc: DataConnect,
  budget: {
    categoryId: string;
    period: BudgetPeriod;
    userId: string;
  },
  date: Date,
): Promise<bigint> {
  const { start, end } = budgetPeriodRange(budget.period, date);
  const { data } = await listBudgetTransactions(dc, {
    userId: budget.userId,
    categoryId: budget.categoryId,
    start: start.toISOString(),
    end: end.toISOString(),
    limit: 1000,
  });
  return data.transactions.reduce(
    (total, transaction) => total + BigInt(transaction.amountMinor),
    0n,
  );
}

export async function createBudgetAlerts(
  dc: DataConnect,
  userId: string,
  date: Date,
): Promise<void> {
  const { data: budgetData } = await listBudgets(dc, {
    userId,
    limit: 1000,
  });
  if (budgetData.budgets.length === 0) return;

  const { data: userData } = await getUser(dc, { id: userId });
  const language = userData.user?.profile?.language ?? 'en';

  for (const budget of budgetData.budgets) {
    const spent = await getBudgetSpent(dc, budget, date);
    if (spent < BigInt(budget.limitMinor)) continue;

    const { start } = budgetPeriodRange(budget.period, date);
    const dedupeKey = `budget:${budget.id}:${start.toISOString()}`;
    const isSpanish = language === 'es';
    const body = isSpanish
      ? `El gasto en ${budget.category.name} alcanzó el límite configurado.`
      : `Spending in ${budget.category.name} reached its configured limit.`;
    const metadata = {
      budgetId: budget.id,
      categoryId: budget.categoryId,
      periodStart: start.toISOString(),
      spentMinorUnits: spent.toString(),
      limitMinorUnits: BigInt(budget.limitMinor).toString(),
    };
    const { data: notificationData } = await getNotificationByDedupeKey(dc, {
      dedupeKey,
    });
    const existing = notificationData.notifications[0];
    if (existing === undefined) {
      await insertNotification(dc, {
        userId,
        type: 'BUDGET_LIMIT_REACHED' as SqlNotificationType,
        title: isSpanish ? 'Límite de presupuesto alcanzado' : 'Budget limit reached',
        body,
        metadata,
        dedupeKey,
      });
    } else {
      await updateNotificationAlert(dc, {
        id: existing.id,
        body,
        metadata,
      });
    }
  }
}
