import type { PrismaClient } from '../../generated/prisma/client';
import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

import type { AuthGateway } from '../../shared/auth';
import { principalOf } from '../../shared/auth';
import { ApiError } from '../../shared/errors';
import { createServiceApp, parse, sendSuccess } from '../../shared/http';
import { uuidSchema } from '../../shared/schemas';
import { ensureUserRecord } from '../../shared/users';

const idParamsSchema = z.object({ id: uuidSchema });

export function createNotificationServiceApp(
  prisma: PrismaClient,
  authGateway: AuthGateway,
): FastifyInstance {
  const app = createServiceApp(authGateway);

  app.get('/v1/notifications', async (request, reply) => {
    const principal = principalOf(request);
    await ensureUserRecord(prisma, principal);
    const notifications = await prisma.notification.findMany({
      where: { userId: principal.uid },
      orderBy: { createdAt: 'desc' },
      take: 100,
    });
    return sendSuccess(reply, notifications);
  });

  app.patch('/v1/notifications/:id/read', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const notification = await prisma.notification.findFirst({
      where: { id, userId: principal.uid },
      select: { id: true },
    });
    if (notification === null) {
      throw new ApiError(404, 'NOT_FOUND', 'Notification not found.');
    }
    const updated = await prisma.notification.update({
      where: { id },
      data: { readAt: new Date() },
    });
    return sendSuccess(reply, updated);
  });

  return app;
}
