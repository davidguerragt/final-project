import type { DataConnect } from 'firebase-admin/data-connect';
import type { FastifyInstance } from 'fastify';
import { z } from 'zod';

import { deleteUser, getUser, upsertProfile } from '@optio/sql-connect-admin';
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
  dc: DataConnect,
  authGateway: AuthGateway,
): FastifyInstance {
  const app = createServiceApp(authGateway);

  app.get('/v1/users/me', async (request, reply) => {
    const principal = principalOf(request);
    const user = await ensureUserRecord(dc, principal);
    return sendSuccess(reply, user);
  });

  app.put('/v1/users/me', async (request, reply) => {
    const principal = principalOf(request);
    const input = parse(profileSchema, request.body ?? {});
    const user = await ensureUserRecord(dc, principal);
    await saveProfile(dc, principal.uid, user.profile, input);
    const updated = (await getUser(dc, { id: principal.uid })).data.user;
    return sendSuccess(reply, updated);
  });

  app.patch('/v1/users/me', async (request, reply) => {
    const principal = principalOf(request);
    const input = parse(profileSchema, request.body);
    if (Object.keys(input).length === 0) {
      throw new ApiError(400, 'EMPTY_UPDATE', 'Provide at least one profile field.');
    }

    const user = await ensureUserRecord(dc, principal);
    await saveProfile(dc, principal.uid, user.profile, input);
    const updated = (await getUser(dc, { id: principal.uid })).data.user;
    return sendSuccess(reply, updated);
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

    await deleteUser(dc, { id: principal.uid });
    await authGateway.deleteUser(principal.uid);
    return sendSuccess(reply, { deleted: true });
  });

  return app;
}

async function saveProfile(
  dc: DataConnect,
  userId: string,
  current: {
    firstName: string;
    lastName: string;
    phone?: string | null;
    address?: string | null;
    language: string;
  } | null | undefined,
  input: z.infer<typeof profileSchema>,
): Promise<void> {
  await upsertProfile(dc, {
    userId,
    firstName: input.firstName ?? current?.firstName ?? '',
    lastName: input.lastName ?? current?.lastName ?? '',
    phone: input.phone === undefined ? current?.phone ?? null : input.phone,
    address: input.address === undefined ? current?.address ?? null : input.address,
    language: input.language ?? current?.language ?? 'en',
    now: new Date().toISOString(),
  });
}
