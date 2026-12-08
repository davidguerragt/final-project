import { z } from 'zod';

export const uuidSchema = z.union([
  z.string().uuid(),
  z.string().regex(/^[0-9a-f]{32}$/i),
]);
export const positiveMinorUnitsSchema = z
  .number()
  .int()
  .safe()
  .positive();
export const nonNegativeMinorUnitsSchema = z
  .number()
  .int()
  .safe()
  .nonnegative();
export const currencyCodeSchema = z.string().regex(/^[A-Z]{3}$/);

export const accountTypeSchema = z.enum(['CASH', 'BANK']);
export const transactionTypeSchema = z.enum(['INCOME', 'EXPENSE']);
export const categoryTypeSchema = z.enum(['INCOME', 'EXPENSE', 'BOTH']);
export const budgetPeriodSchema = z.enum(['WEEKLY', 'MONTHLY', 'YEARLY']);

export const isoDateSchema = z.iso.datetime({ offset: true }).transform(
  (value) => new Date(value),
);
