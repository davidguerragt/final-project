import type { FastifyInstance, FastifyRequest } from 'fastify';

import { ApiError } from './errors';

export interface Principal {
  uid: string;
  email: string | null;
  emailVerified: boolean;
  authTime: number;
}

export interface AuthGateway {
  verifyIdToken(token: string): Promise<Principal>;
  deleteUser(uid: string): Promise<void>;
}

export class InvalidTokenError extends Error {
  constructor() {
    super('The Firebase ID token is invalid.');
    this.name = 'InvalidTokenError';
  }
}

declare module 'fastify' {
  interface FastifyRequest {
    principal: Principal | null;
  }
}

export function attachAuthentication(
  app: FastifyInstance,
  authGateway: AuthGateway,
): void {
  app.decorateRequest('principal', null);
  app.addHook('preHandler', async (request, reply) => {
    if (request.url === '/health') return;

    const token = readBearerToken(request);
    if (token === null) {
      throw new ApiError(401, 'AUTHENTICATION_REQUIRED', 'Sign-in is required.');
    }

    try {
      request.principal = await authGateway.verifyIdToken(token);
    } catch (error) {
      if (error instanceof InvalidTokenError) {
        throw new ApiError(401, 'INVALID_TOKEN', 'The sign-in token is invalid.');
      }
      throw error;
    }
  });
}

export function principalOf(request: FastifyRequest): Principal {
  if (request.principal === null) {
    throw new ApiError(401, 'AUTHENTICATION_REQUIRED', 'Sign-in is required.');
  }
  return request.principal;
}

function readBearerToken(request: FastifyRequest): string | null {
  const authorization = request.headers.authorization;
  if (authorization === undefined) return null;

  const match = /^Bearer\s+([^\s]+)$/i.exec(authorization);
  return match?.[1] ?? null;
}
