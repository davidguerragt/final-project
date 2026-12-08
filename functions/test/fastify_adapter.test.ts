import Fastify from 'fastify';
import { describe, expect, it } from 'vitest';

import {
  forwardToFastify,
  type CloudFunctionResponse,
} from '../src/shared/fastify_adapter';

describe('Cloud Functions Fastify adapter', () => {
  it('forwards the raw request body and response', async () => {
    const app = Fastify();
    let receivedBody: unknown;
    app.post('/v1/categories', async (request) => {
      receivedBody = request.body;
      return { success: true };
    });
    app.get('/health', async () => ({ status: 'ok' }));
    await app.ready();

    const result = {
      headers: {} as Record<string, string | number | readonly string[]>,
      statusCode: 0,
      body: Buffer.alloc(0),
    };
    const response: CloudFunctionResponse = {
      get statusCode() {
        return result.statusCode;
      },
      set statusCode(value) {
        result.statusCode = value;
      },
      setHeader(name, value) {
        result.headers[name] = value;
      },
      end(body) {
        result.body = body;
      },
    };

    await forwardToFastify(
      app,
      {
        method: 'POST',
        url: '/v1/categories?source=sync',
        headers: {
          authorization: 'Bearer test-token',
          'content-type': 'application/json',
        },
        rawBody: Buffer.from('{"name":"Food"}'),
      },
      response,
    );

    expect(receivedBody).toEqual({ name: 'Food' });
    expect(result.statusCode).toBe(200);
    expect(result.headers['content-type']).toContain('application/json');
    expect(result.body.toString()).toBe('{"success":true}');

    await forwardToFastify(
      app,
      {
        method: 'GET',
        url: '/health',
        headers: {},
      },
      response,
    );

    expect(result.statusCode).toBe(200);
    expect(result.body.toString()).toBe('{"status":"ok"}');
    await app.close();
  });
});
