import type { PrismaClient, User } from '../generated/prisma/client';

import type { Principal } from './auth';
import { ApiError } from './errors';

export async function ensureUserRecord(
  prisma: PrismaClient,
  principal: Principal,
): Promise<User> {
  if (principal.email === null) {
    throw new ApiError(
      403,
      'EMAIL_REQUIRED',
      'A verified email account is required.',
    );
  }

  return prisma.user.upsert({
    where: { id: principal.uid },
    create: { id: principal.uid, email: principal.email },
    update: { email: principal.email },
  });
}
