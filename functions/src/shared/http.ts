import {
  DataConnectErrorCode,
  FirebaseDataConnectError,
} from 'firebase-admin/data-connect';
import Fastify, {
  type FastifyInstance,
  type FastifyReply,
  type FastifyRequest,
} from 'fastify';
import { ZodError, type ZodType } from 'zod';

import type { AuthGateway } from './auth';
import { attachAuthentication } from './auth';
import { ApiError } from './errors';

interface ApiErrorDetail {
  code: string;
  message: string;
}

export function createServiceApp(authGateway: AuthGateway): FastifyInstance {
  const app = Fastify({ logger: true });

  attachAuthentication(app, authGateway);

  app.get('/health', async (_request, reply) =>
    sendSuccess(reply, { status: 'ok' }),
  );

  app.setNotFoundHandler((_request, reply) =>
    sendFailure(reply, 404, 'NOT_FOUND', 'The requested resource was not found.'),
  );

  app.setErrorHandler((error, request, reply) => {
    if (error instanceof ApiError) {
      request.log.warn(
        {
          statusCode: error.statusCode,
          errorCode: error.code,
          details: error.details,
        },
        'API request rejected.',
      );
      return sendFailure(reply, error.statusCode, error.code, error.message);
    }
    if (error instanceof ZodError) {
      return sendFailure(
        reply,
        400,
        'INVALID_REQUEST',
        'The request contains invalid data.',
      );
    }
    if (error instanceof FirebaseDataConnectError) {
      const message = error.message.toLowerCase();
      if (
        message.includes('duplicate key') ||
        message.includes('unique constraint') ||
        message.includes('already exists')
      ) {
        return sendFailure(
          reply,
          409,
          'DUPLICATE_RESOURCE',
          'A resource with those details already exists.',
        );
      }
      if (error.code === DataConnectErrorCode.NOT_FOUND) {
        return sendFailure(reply, 404, 'NOT_FOUND', 'The resource was not found.');
      }
      if (
        message.includes('foreign key') ||
        message.includes('referenced')
      ) {
        return sendFailure(
          reply,
          409,
          'RESOURCE_IN_USE',
          'The resource is referenced by other data.',
        );
      }
    }

    request.log.error({ err: error }, 'Unhandled API error');
    return sendFailure(
      reply,
      500,
      'INTERNAL_ERROR',
      'The request could not be completed.',
    );
  });

  return app;
}

export function parse<T>(schema: ZodType<T>, value: unknown): T {
  const result = schema.safeParse(value);
  if (!result.success) {
    throw new ApiError(
      400,
      'INVALID_REQUEST',
      'The request contains invalid data.',
      {
        issues: result.error.issues.map(({ code, path }) => ({ code, path })),
      },
    );
  }
  return result.data;
}

export function sendSuccess(
  reply: FastifyReply,
  data: unknown,
  statusCode = 200,
): FastifyReply {
  return reply.code(statusCode).send({ success: true, data });
}

export function sendFailure(
  reply: FastifyReply,
  statusCode: number,
  code: string,
  message: string,
): FastifyReply {
  const error: ApiErrorDetail = { code, message };
  return reply.code(statusCode).send({ success: false, error });
}

export function readConfirmationHeader(request: FastifyRequest): string | null {
  const value = request.headers['x-confirmation'];
  return typeof value === 'string' ? value : null;
}
