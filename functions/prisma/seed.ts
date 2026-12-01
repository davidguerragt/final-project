import {
  AccountType,
  BudgetPeriod,
  CategoryType,
  PrismaClient,
} from '../src/generated/prisma/client';
import { PrismaPg } from '@prisma/adapter-pg';

const databaseUrl = process.env.DATABASE_URL;
if (databaseUrl === undefined) {
  throw new Error('DATABASE_URL must be set before seeding.');
}

const prisma = new PrismaClient({
  adapter: new PrismaPg({ connectionString: databaseUrl }),
});
const seedUserId = 'local-seed-user';
const seedAccountId = 'f51f7f52-75e5-4db4-b6fd-3055b02f6cd9';
const seedCategoryId = 'efb09bf5-b242-45d7-b5cf-478fd3e3b18d';
const seedBudgetId = '4837d64e-a32a-4888-bdde-83f54bed94fb';

async function seed(): Promise<void> {
  await prisma.user.upsert({
    where: { id: seedUserId },
    create: {
      id: seedUserId,
      email: 'seed@example.invalid',
      profile: { create: { firstName: 'Local', lastName: 'Demo' } },
    },
    update: {},
  });

  await prisma.account.upsert({
    where: { id: seedAccountId },
    create: {
      id: seedAccountId,
      userId: seedUserId,
      name: 'Demo cash account',
      type: AccountType.CASH,
      initialBalanceMinor: 100000n,
    },
    update: {},
  });

  await prisma.category.upsert({
    where: { id: seedCategoryId },
    create: {
      id: seedCategoryId,
      userId: seedUserId,
      name: 'Food',
      type: CategoryType.EXPENSE,
    },
    update: {},
  });

  await prisma.budget.upsert({
    where: { id: seedBudgetId },
    create: {
      id: seedBudgetId,
      userId: seedUserId,
      categoryId: seedCategoryId,
      limitMinor: 30000n,
      period: BudgetPeriod.MONTHLY,
    },
    update: {},
  });
}

seed()
  .catch((error: unknown) => {
    console.error('Failed to seed the local database.', error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
