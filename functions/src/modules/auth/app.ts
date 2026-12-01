import type { PrismaClient } from '../../generated/prisma/client';
import type { FastifyInstance } from 'fastify';

import type { AuthGateway } from '../../shared/auth';
import { principalOf } from '../../shared/auth';
import { createServiceApp, sendSuccess } from '../../shared/http';

export function createAuthServiceApp(
  _prisma: PrismaClient,
  authGateway: AuthGateway,
): FastifyInstance {
  const app = createServiceApp(authGateway);

  app.get('/v1/auth/me', async (request, reply) => {
    const principal = principalOf(request);
    return sendSuccess(reply, {
      uid: principal.uid,
      email: principal.email,
      emailVerified: principal.emailVerified,
      authTime: principal.authTime,
    });
  });

  return app;
}
