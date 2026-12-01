import { getAuth } from 'firebase-admin/auth';

import type { AuthGateway, Principal } from '../shared/auth';
import { InvalidTokenError } from '../shared/auth';

export class FirebaseAuthGateway implements AuthGateway {
  async verifyIdToken(token: string): Promise<Principal> {
    let decoded;
    try {
      decoded = await getAuth().verifyIdToken(token, true);
    } catch (error) {
      const code = readErrorCode(error);
      if (
        code === 'auth/id-token-expired' ||
        code === 'auth/id-token-revoked' ||
        code === 'auth/invalid-id-token' ||
        code === 'auth/argument-error' ||
        code === 'auth/user-disabled'
      ) {
        throw new InvalidTokenError();
      }
      throw error;
    }

    return {
      uid: decoded.uid,
      email: decoded.email ?? null,
      emailVerified: decoded.email_verified === true,
      authTime: decoded.auth_time,
    };
  }

  async deleteUser(uid: string): Promise<void> {
    await getAuth().deleteUser(uid);
  }
}

function readErrorCode(error: unknown): string | null {
  if (
    typeof error === 'object' &&
    error !== null &&
    'code' in error &&
    typeof error.code === 'string'
  ) {
    return error.code;
  }
  return null;
}
