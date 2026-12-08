import type { FastifyInstance } from 'fastify';

export interface CloudFunctionRequest {
  method: string;
  url: string;
  headers: Record<string, string | string[]>;
  rawBody?: Buffer;
}

export interface CloudFunctionResponse {
  statusCode: number;
  setHeader(name: string, value: string | number | readonly string[]): void;
  end(body: Buffer): void;
}

export async function forwardToFastify(
  app: FastifyInstance,
  request: CloudFunctionRequest,
  response: CloudFunctionResponse,
): Promise<void> {
  const result = await app.inject({
    method: request.method,
    url: request.url,
    headers: request.headers,
    payload: request.rawBody?.length ? request.rawBody : undefined,
  });

  for (const [name, value] of Object.entries(result.headers)) {
    if (value !== undefined) response.setHeader(name, value);
  }
  response.statusCode = result.statusCode;
  response.end(result.rawPayload);
}
