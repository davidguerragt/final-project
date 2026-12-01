import type { Prisma, PrismaClient } from '../../generated/prisma/client';
import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

import type { AuthGateway } from '../../shared/auth';
import { principalOf } from '../../shared/auth';
import { ApiError } from '../../shared/errors';
import {
  createServiceApp,
  parse,
  readConfirmationHeader,
  sendSuccess,
} from '../../shared/http';
import { ensureUserRecord } from '../../shared/users';

const profileSchema = z.object({
  firstName: z.string().trim().max(100).optional(),
  lastName: z.string().trim().max(100).optional(),
  phone: z.string().trim().max(40).nullable().optional(),
  address: z.string().trim().max(300).nullable().optional(),
  language: z.enum(['en', 'es']).optional(),
});

const deleteConfirmation = 'DELETE ACCOUNT';
const recentAuthenticationWindowSeconds = 5 * 60;

export function createUserServiceApp(
  prisma: PrismaClient,
  authGateway: AuthGateway,
): FastifyInstance {
  const app = createServiceApp(authGateway);

  app.get('/v1/users/me', async (request, reply) => {
    const principal = principalOf(request);
    await ensureUserRecord(prisma, principal);
    const user = await prisma.user.findUniqueOrThrow({
      where: { id: principal.uid },
      include: { profile: true },
    });
    return sendSuccess(reply, user);
  });

  app.put('/v1/users/me', async (request, reply) => {
    const principal = principalOf(request);
    const input = parse(profileSchema, request.body ?? {});
    await ensureUserRecord(prisma, principal);
    const user = await prisma.user.update({
      where: { id: principal.uid },
      data: {
        profile: {
          upsert: {
            create: input,
            update: input,
          },
        },
      },
      include: { profile: true },
    });
    return sendSuccess(reply, user);
  });

  app.patch('/v1/users/me', async (request, reply) => {
    const principal = principalOf(request);
    const input = parse(profileSchema, request.body);
    if (Object.keys(input).length === 0) {
      throw new ApiError(400, 'EMPTY_UPDATE', 'Provide at least one profile field.');
    }

    await ensureUserRecord(prisma, principal);
    const user = await prisma.user.update({
      where: { id: principal.uid },
      data: {
        profile: {
          upsert: {
            create: input,
            update: input,
          },
        },
      },
      include: { profile: true },
    });
    return sendSuccess(reply, user);
  });

  app.delete('/v1/users/me', async (request, reply) => {
    const principal = principalOf(request);
    const authenticatedForSeconds = Math.floor(Date.now() / 1000) - principal.authTime;
    if (
      readConfirmationHeader(request) !== deleteConfirmation ||
      authenticatedForSeconds < 0 ||
      authenticatedForSeconds > recentAuthenticationWindowSeconds
    ) {
      throw new ApiError(
        403,
        'RECENT_AUTH_AND_CONFIRMATION_REQUIRED',
        'Reauthenticate and confirm account deletion to continue.',
      );
    }

    await deleteUserData(prisma, principal.uid);
    await authGateway.deleteUser(principal.uid);
    return sendSuccess(reply, { deleted: true });
  });

  return app;
}

async function deleteUserData(
  prisma: PrismaClient,
  userId: string,
): Promise<void> {
  await prisma.$transaction(async (transaction: Prisma.TransactionClient) => {
    await transaction.transaction.deleteMany({
      where: { account: { userId } },
    });
    await transaction.budget.deleteMany({ where: { userId } });
    await transaction.notification.deleteMany({ where: { userId } });
    await transaction.account.deleteMany({ where: { userId } });
    await transaction.category.deleteMany({ where: { userId } });
    await transaction.user.deleteMany({ where: { id: userId } });
  });
}
