import type { DataConnect } from 'firebase-admin/data-connect';
import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

import {
  getNotification,
  listNotifications,
  updateNotificationRead,
} from '@optio/sql-connect-admin';
import type { AuthGateway } from '../../shared/auth';
import { principalOf } from '../../shared/auth';
import { ApiError } from '../../shared/errors';
import { createServiceApp, parse, sendSuccess } from '../../shared/http';
import { uuidSchema } from '../../shared/schemas';
import { ensureUserRecord } from '../../shared/users';

const idParamsSchema = z.object({ id: uuidSchema });

export function createNotificationServiceApp(
  dc: DataConnect,
  authGateway: AuthGateway,
): FastifyInstance {
  const app = createServiceApp(authGateway);

  app.get('/v1/notifications', async (request, reply) => {
    const principal = principalOf(request);
    await ensureUserRecord(dc, principal);
    const { data } = await listNotifications(dc, {
      userId: principal.uid,
      limit: 100,
    });
    return sendSuccess(reply, data.notifications);
  });

  app.patch('/v1/notifications/:id/read', async (request, reply) => {
    const principal = principalOf(request);
    const { id } = parse(idParamsSchema, request.params);
    const { data } = await getNotification(dc, { id });
    const notification = data.notification;
    if (notification?.userId !== principal.uid) {
      throw new ApiError(404, 'NOT_FOUND', 'Notification not found.');
    }
    await updateNotificationRead(dc, {
      id,
      readAt: new Date().toISOString(),
    });
    const updated = (await getNotification(dc, { id })).data.notification;
    return sendSuccess(reply, updated);
  });

  return app;
}
