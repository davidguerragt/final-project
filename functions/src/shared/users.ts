import type { DataConnect } from 'firebase-admin/data-connect';

import { getUser, upsertUser } from '@optio/sql-connect-admin';
import type { Principal } from './auth';
import { ApiError } from './errors';

export async function ensureUserRecord(
  dc: DataConnect,
  principal: Principal,
): Promise<NonNullable<Awaited<ReturnType<typeof getUser>>['data']['user']>> {
  if (principal.email === null) {
    throw new ApiError(
      403,
      'EMAIL_REQUIRED',
      'A verified email account is required.',
    );
  }

  await upsertUser(dc, {
    id: principal.uid,
    email: principal.email,
    now: new Date().toISOString(),
  });
  const { data } = await getUser(dc, { id: principal.uid });
  if (data.user === undefined || data.user === null) {
    throw new Error('The SQL Connect user record could not be loaded.');
  }
  return data.user;
}
