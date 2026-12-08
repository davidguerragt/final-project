import { createMcpHandler } from '@modelcontextprotocol/server';
import {
  hostHeaderValidation,
  originValidation,
  toWebRequest,
} from '@modelcontextprotocol/node';
import { onRequest } from 'firebase-functions/v2/https';

import type { AuthGateway } from '../../shared/auth';
import { InvalidTokenError } from '../../shared/auth';
import type { BackendServiceApps } from './server';
import { createBackendMcpServer } from './server';

const region = 'us-east4';

export function createMcpFunction(
  authGateway: AuthGateway,
  getServices: () => BackendServiceApps,
) {
  const validateHost = hostHeaderValidation(allowedHostnames());
  const validateOrigin = originValidation(allowedOriginHostnames());

  return onRequest(
    { timeoutSeconds: 60, invoker: 'public' },
    async (request, response) => {
    if (!validateHost(request, response) || !validateOrigin(request, response)) {
      return;
    }

    if (request.method !== 'GET' && request.method !== 'POST') {
      response.set('Allow', 'GET, POST').status(405).end();
      return;
    }

    const token = readBearerToken(request.headers.authorization);
    if (token === null) {
      response.status(401).json({
        success: false,
        error: {
          code: 'AUTHENTICATION_REQUIRED',
          message: 'A Firebase ID token is required.',
        },
      });
      return;
    }

    try {
      await authGateway.verifyIdToken(token);
    } catch (error) {
      if (error instanceof InvalidTokenError) {
        response.status(401).json({
          success: false,
          error: {
            code: 'INVALID_TOKEN',
            message: 'The Firebase ID token is invalid.',
          },
        });
        return;
      }
      console.error('MCP authentication failed.', error);
      response.status(500).json({
        success: false,
        error: {
          code: 'AUTHENTICATION_UNAVAILABLE',
          message: 'The request could not be authenticated.',
        },
      });
      return;
    }

    const handler = createMcpHandler(
      () => createBackendMcpServer(token, getServices()),
      { responseMode: 'json' },
    );
    try {
      const mcpRequest = await toWebRequest(request, request.body);
      const mcpResponse = await handler.fetch(mcpRequest);
      response.status(mcpResponse.status);
      mcpResponse.headers.forEach((value, name) => {
        response.setHeader(name, value);
      });
      response.send(Buffer.from(await mcpResponse.arrayBuffer()));
    } catch (error) {
      console.error('MCP request failed.', error);
      if (!response.headersSent) {
        response.status(500).json({
          success: false,
          error: {
            code: 'MCP_REQUEST_FAILED',
            message: 'The MCP request could not be completed.',
          },
          },
        );
      }
    } finally {
      await handler.close().catch((error: unknown) => {
        console.error('Failed to close the MCP request handler.', error);
      });
    }
  });
}

function allowedHostnames(): string[] {
  const configured = readHostnameList(process.env.MCP_ALLOWED_HOSTNAMES);
  const projectId =
    process.env.GCLOUD_PROJECT ?? process.env.GOOGLE_CLOUD_PROJECT;
  if (projectId !== undefined && projectId.length > 0) {
    configured.push(`${region}-${projectId}.cloudfunctions.net`);
  }
  if (process.env.FUNCTIONS_EMULATOR === 'true') {
    configured.push('localhost', '127.0.0.1', '[::1]');
  }
  return [...new Set(configured)];
}

function allowedOriginHostnames(): string[] {
  return readHostnameList(process.env.MCP_ALLOWED_ORIGINS);
}

function readHostnameList(value: string | undefined): string[] {
  return (value ?? '')
    .split(',')
    .map((hostname) => hostname.trim())
    .filter((hostname) => hostname.length > 0);
}

function readBearerToken(header: string | string[] | undefined): string | null {
  if (typeof header !== 'string') return null;
  return /^Bearer\s+([^\s]+)$/i.exec(header)?.[1] ?? null;
}
