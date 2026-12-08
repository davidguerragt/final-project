import { Client, StreamableHTTPClientTransport } from '@modelcontextprotocol/client';
import { createMcpHandler } from '@modelcontextprotocol/server';
import Fastify, { type FastifyInstance } from 'fastify';
import { afterEach, describe, expect, it } from 'vitest';

import type { BackendServiceApps } from '../src/modules/mcp/server';
import { createBackendMcpServer } from '../src/modules/mcp/server';

describe('backend MCP server', () => {
  const resources: Array<{
    apps: BackendServiceApps;
    client: Client;
    handler: ReturnType<typeof createMcpHandler>;
  }> = [];

  afterEach(async () => {
    for (const resource of resources.splice(0)) {
      await resource.client.close();
      await resource.handler.close();
      await Promise.all(Object.values(resource.apps).map((app) => app.close()));
    }
  });

  it('exposes every backend operation and forwards authenticated calls', async () => {
    const apps: BackendServiceApps = {
      auth: createStubService('auth'),
      budgets: createStubService('budgets'),
      finance: createStubService('finance'),
      notifications: createStubService('notifications'),
      users: createStubService('users'),
    };
    const handler = createMcpHandler(
      () => createBackendMcpServer('firebase-id-token', apps),
      { responseMode: 'json' },
    );
    const transport = new StreamableHTTPClientTransport(
      new URL('http://mcp.test/mcp'),
      {
        fetch: (url, init) => handler.fetch(new Request(url, init)),
      },
    );
    const client = new Client(
      { name: 'backend-mcp-test', version: '1.0.0' },
      { versionNegotiation: { mode: 'auto' } },
    );
    resources.push({ apps, client, handler });
    await client.connect(transport);

    const tools = await client.listTools();
    expect(tools.tools.map((tool) => tool.name).sort()).toEqual(
      [
        'auth_me',
        'backend_health',
        'budgets_delete',
        'budgets_list',
        'budgets_patch',
        'budgets_upsert',
        'finance_delete_account',
        'finance_delete_category',
        'finance_delete_transaction',
        'finance_get_account',
        'finance_list_accounts',
        'finance_list_categories',
        'finance_list_transactions',
        'finance_patch_account',
        'finance_patch_category',
        'finance_patch_transaction',
        'finance_upsert_account',
        'finance_upsert_category',
        'finance_upsert_transaction',
        'notifications_list',
        'notifications_mark_read',
        'users_delete_account',
        'users_get_profile',
        'users_patch_profile',
        'users_update_profile',
      ].sort(),
    );

    const transactionList = await client.callTool({
      name: 'finance_list_transactions',
      arguments: {
        accountId: 'c0d4ab59-cdce-4b79-9a75-2f96e37814e2',
        from: '2026-01-01T00:00:00Z',
      },
    });
    expect(transactionList.isError).not.toBe(true);
    expect(transactionList.structuredContent?.result).toMatchObject({
      service: 'finance',
      method: 'GET',
      path: '/v1/transactions?accountId=c0d4ab59-cdce-4b79-9a75-2f96e37814e2&from=2026-01-01T00%3A00%3A00Z',
      authorization: 'Bearer firebase-id-token',
    });

    const deleteUser = await client.callTool({
      name: 'users_delete_account',
      arguments: { confirmation: 'DELETE ACCOUNT' },
    });
    expect(deleteUser.isError).not.toBe(true);
    expect(deleteUser.structuredContent?.result).toMatchObject({
      service: 'users',
      method: 'DELETE',
      path: '/v1/users/me',
      authorization: 'Bearer firebase-id-token',
      confirmation: 'DELETE ACCOUNT',
    });
  });
});

function createStubService(name: string): FastifyInstance {
  const app = Fastify();
  app.route({
    method: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE'],
    url: '/*',
    handler: async (request) => ({
      success: true,
      data: {
        service: name,
        method: request.method,
        path: request.url,
        authorization: request.headers.authorization,
        confirmation: request.headers['x-confirmation'],
        body: request.body,
      },
    }),
  });
  return app;
}
