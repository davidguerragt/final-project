import type { FastifyInstance, HTTPMethods } from 'fastify';
import { McpServer } from '@modelcontextprotocol/server';
import { z } from 'zod';

import { uuidSchema } from '../../shared/schemas';

export interface BackendServiceApps {
  auth: FastifyInstance;
  budgets: FastifyInstance;
  finance: FastifyInstance;
  notifications: FastifyInstance;
  users: FastifyInstance;
}

type ServiceName = keyof BackendServiceApps;

interface ApiCall {
  service: ServiceName;
  method: HTTPMethods;
  path: string;
  body?: Record<string, unknown>;
  headers?: Record<string, string>;
}

const emptyInput = z.object({}).strict();
const outputSchema = z.object({ result: z.unknown() });
const idInput = z.object({ id: uuidSchema.describe('Resource UUID.') }).strict();
const accountType = z.enum(['CASH', 'BANK']);
const categoryType = z.enum(['INCOME', 'EXPENSE', 'BOTH']);
const transactionType = z.enum(['INCOME', 'EXPENSE']);
const budgetPeriod = z.enum(['WEEKLY', 'MONTHLY', 'YEARLY']);
const dateTime = z.iso.datetime({ offset: true });

const profileInput = z
  .object({
    firstName: z.string().trim().max(100).optional(),
    lastName: z.string().trim().max(100).optional(),
    phone: z.string().trim().max(40).nullable().optional(),
    address: z.string().trim().max(300).nullable().optional(),
    language: z.enum(['en', 'es']).optional(),
  })
  .strict();

const profilePatchInput = profileInput.refine(
  (value) => Object.keys(value).length > 0,
  'Provide at least one profile field.',
);

const accountUpsertInput = z
  .object({
    id: uuidSchema.optional().describe('Existing account UUID.'),
    name: z.string().trim().min(1).max(100),
    type: accountType,
    initialBalanceMinor: z.number().int().safe().nonnegative().optional(),
    currencyCode: z.string().regex(/^[A-Z]{3}$/).optional(),
    bankName: z.string().trim().max(100).nullable().optional(),
  })
  .strict();

const accountPatchInput = z
  .object({
    name: z.string().trim().min(1).max(100).optional(),
    type: accountType.optional(),
    initialBalanceMinor: z.number().int().safe().nonnegative().optional(),
    currencyCode: z.string().regex(/^[A-Z]{3}$/).optional(),
    bankName: z.string().trim().max(100).nullable().optional(),
  })
  .strict()
  .refine(
    (value) => Object.keys(value).length > 0,
    'Provide at least one account field.',
  );

const categoryUpsertInput = z
  .object({
    id: uuidSchema.optional().describe('Existing category UUID.'),
    name: z.string().trim().min(1).max(80),
    description: z.string().trim().max(200).optional(),
    type: categoryType.optional(),
  })
  .strict();

const categoryPatchInput = z
  .object({
    name: z.string().trim().min(1).max(80).optional(),
    description: z.string().trim().max(200).optional(),
    type: categoryType.optional(),
  })
  .strict()
  .refine(
    (value) => Object.keys(value).length > 0,
    'Provide at least one category field.',
  );

const transactionUpsertInput = z
  .object({
    id: uuidSchema.optional().describe('Existing transaction UUID.'),
    accountId: uuidSchema,
    categoryId: uuidSchema,
    type: transactionType,
    amountMinor: z.number().int().safe().positive(),
    date: dateTime,
    description: z.string().trim().max(500).optional(),
  })
  .strict();

const transactionPatchInput = z
  .object({
    accountId: uuidSchema.optional(),
    categoryId: uuidSchema.optional(),
    type: transactionType.optional(),
    amountMinor: z.number().int().safe().positive().optional(),
    date: dateTime.optional(),
    description: z.string().trim().max(500).optional(),
  })
  .strict()
  .refine(
    (value) => Object.keys(value).length > 0,
    'Provide at least one transaction field.',
  );

const transactionListInput = z
  .object({
    accountId: uuidSchema.optional(),
    categoryId: uuidSchema.optional(),
    from: dateTime.optional(),
    to: dateTime.optional(),
  })
  .strict();

const budgetUpsertInput = z
  .object({
    id: uuidSchema.optional().describe('Existing budget UUID.'),
    categoryId: uuidSchema,
    limitMinor: z.number().int().safe().positive(),
    period: budgetPeriod,
  })
  .strict();

const budgetPatchInput = z
  .object({
    categoryId: uuidSchema.optional(),
    limitMinor: z.number().int().safe().positive().optional(),
    period: budgetPeriod.optional(),
  })
  .strict()
  .refine(
    (value) => Object.keys(value).length > 0,
    'Provide at least one budget field.',
  );

const confirmationInput = z
  .object({
    confirmation: z
      .literal('DELETE ACCOUNT')
      .describe('Type DELETE ACCOUNT to confirm permanent account deletion.'),
  })
  .strict();

export function createBackendMcpServer(
  token: string,
  services: BackendServiceApps,
): McpServer {
  const server = new McpServer(
    { name: 'optio-backend', version: '1.0.0' },
    { maxToolInputElements: 100 },
  );

  server.registerTool(
    'backend_health',
    {
      title: 'Check backend health',
      description: 'Check the health of every backend service.',
      inputSchema: emptyInput,
      outputSchema,
      annotations: { readOnlyHint: true },
    },
    async () => {
      const results = await Promise.all(
        Object.entries(services).map(async ([name, app]) => {
          const response = await app.inject({ method: 'GET', url: '/health' });
          return {
            service: name,
            status: response.statusCode,
            response: JSON.parse(response.payload) as unknown,
          };
        }),
      );
      const structuredContent = { result: results };
      return {
        content: [{ type: 'text', text: JSON.stringify(structuredContent) }],
        structuredContent,
      };
    },
  );

  const run = (name: string, call: ApiCall) =>
    runApiTool(name, services, token, call);

  server.registerTool(
    'auth_me',
    {
      title: 'Get authenticated identity',
      description: 'Return the Firebase-authenticated user identity and authentication time.',
      inputSchema: emptyInput,
      outputSchema,
      annotations: { readOnlyHint: true },
    },
    async () => run('auth_me', { service: 'auth', method: 'GET', path: '/v1/auth/me' }),
  );
  server.registerTool(
    'users_get_profile',
    {
      title: 'Get user profile',
      description: 'Read the authenticated user profile.',
      inputSchema: emptyInput,
      outputSchema,
      annotations: { readOnlyHint: true },
    },
    async () => run('users_get_profile', { service: 'users', method: 'GET', path: '/v1/users/me' }),
  );
  server.registerTool(
    'users_update_profile',
    {
      title: 'Update user profile',
      description: 'Update profile fields for the authenticated user.',
      inputSchema: profileInput,
      outputSchema,
    },
    async (input) => run('users_update_profile', { service: 'users', method: 'PUT', path: '/v1/users/me', body: input }),
  );
  server.registerTool(
    'users_patch_profile',
    {
      title: 'Patch user profile',
      description: 'Partially update profile fields for the authenticated user.',
      inputSchema: profilePatchInput,
      outputSchema,
    },
    async (input) => run('users_patch_profile', { service: 'users', method: 'PATCH', path: '/v1/users/me', body: input }),
  );
  server.registerTool(
    'users_delete_account',
    {
      title: 'Delete user account',
      description: 'Permanently delete the authenticated user account. Requires recent reauthentication and explicit confirmation.',
      inputSchema: confirmationInput,
      outputSchema,
      annotations: { destructiveHint: true },
    },
    async (input) => run('users_delete_account', {
      service: 'users',
      method: 'DELETE',
      path: '/v1/users/me',
      headers: { 'x-confirmation': input.confirmation },
    }),
  );

  server.registerTool(
    'finance_list_accounts',
    {
      title: 'List accounts',
      description: 'List accounts belonging to the authenticated user.',
      inputSchema: emptyInput,
      outputSchema,
      annotations: { readOnlyHint: true },
    },
    async () => run('finance_list_accounts', { service: 'finance', method: 'GET', path: '/v1/accounts' }),
  );
  server.registerTool(
    'finance_upsert_account',
    {
      title: 'Create or update account',
      description: 'Create an account, or update an existing account when its id is supplied.',
      inputSchema: accountUpsertInput,
      outputSchema,
    },
    async (input) => run('finance_upsert_account', { service: 'finance', method: 'POST', path: '/v1/accounts', body: input }),
  );
  server.registerTool(
    'finance_get_account',
    {
      title: 'Get account',
      description: 'Read one account belonging to the authenticated user.',
      inputSchema: idInput,
      outputSchema,
      annotations: { readOnlyHint: true },
    },
    async ({ id }) => run('finance_get_account', { service: 'finance', method: 'GET', path: `/v1/accounts/${id}` }),
  );
  server.registerTool(
    'finance_patch_account',
    {
      title: 'Patch account',
      description: 'Partially update an account. The backend prevents changing its opening balance after transactions exist.',
      inputSchema: idInput.extend(accountPatchInput.shape).refine(
        ({ id, ...fields }) => id.length > 0 && Object.keys(fields).length > 0,
        'Provide at least one account field.',
      ),
      outputSchema,
    },
    async ({ id, ...body }) => run('finance_patch_account', {
      service: 'finance',
      method: 'PATCH',
      path: `/v1/accounts/${id}`,
      body,
    }),
  );
  server.registerTool(
    'finance_delete_account',
    {
      title: 'Delete account',
      description: 'Delete an account that has no transactions.',
      inputSchema: idInput,
      outputSchema,
      annotations: { destructiveHint: true, idempotentHint: true },
    },
    async ({ id }) => run('finance_delete_account', { service: 'finance', method: 'DELETE', path: `/v1/accounts/${id}` }),
  );

  server.registerTool(
    'finance_list_categories',
    {
      title: 'List categories',
      description: 'List categories belonging to the authenticated user.',
      inputSchema: emptyInput,
      outputSchema,
      annotations: { readOnlyHint: true },
    },
    async () => run('finance_list_categories', { service: 'finance', method: 'GET', path: '/v1/categories' }),
  );
  server.registerTool(
    'finance_upsert_category',
    {
      title: 'Create or update category',
      description: 'Create a category, or update an existing category when its id is supplied.',
      inputSchema: categoryUpsertInput,
      outputSchema,
    },
    async (input) => run('finance_upsert_category', { service: 'finance', method: 'POST', path: '/v1/categories', body: input }),
  );
  server.registerTool(
    'finance_patch_category',
    {
      title: 'Patch category',
      description: 'Partially update a category.',
      inputSchema: idInput.extend(categoryPatchInput.shape).refine(
        ({ id, ...fields }) => id.length > 0 && Object.keys(fields).length > 0,
        'Provide at least one category field.',
      ),
      outputSchema,
    },
    async ({ id, ...body }) => run('finance_patch_category', {
      service: 'finance',
      method: 'PATCH',
      path: `/v1/categories/${id}`,
      body,
    }),
  );
  server.registerTool(
    'finance_delete_category',
    {
      title: 'Delete category',
      description: 'Delete a category that is not referenced by transactions or budgets.',
      inputSchema: idInput,
      outputSchema,
      annotations: { destructiveHint: true, idempotentHint: true },
    },
    async ({ id }) => run('finance_delete_category', { service: 'finance', method: 'DELETE', path: `/v1/categories/${id}` }),
  );

  server.registerTool(
    'finance_list_transactions',
    {
      title: 'List transactions',
      description: 'List transactions with optional account, category, and date-range filters.',
      inputSchema: transactionListInput,
      outputSchema,
      annotations: { readOnlyHint: true },
    },
    async (input) => run('finance_list_transactions', {
      service: 'finance',
      method: 'GET',
      path: withQuery('/v1/transactions', input),
    }),
  );
  server.registerTool(
    'finance_upsert_transaction',
    {
      title: 'Create or update transaction',
      description: 'Create a transaction, or update an existing transaction when its id is supplied.',
      inputSchema: transactionUpsertInput,
      outputSchema,
    },
    async (input) => run('finance_upsert_transaction', { service: 'finance', method: 'POST', path: '/v1/transactions', body: input }),
  );
  server.registerTool(
    'finance_patch_transaction',
    {
      title: 'Patch transaction',
      description: 'Partially update a transaction.',
      inputSchema: idInput.extend(transactionPatchInput.shape).refine(
        ({ id, ...fields }) => id.length > 0 && Object.keys(fields).length > 0,
        'Provide at least one transaction field.',
      ),
      outputSchema,
    },
    async ({ id, ...body }) => run('finance_patch_transaction', {
      service: 'finance',
      method: 'PATCH',
      path: `/v1/transactions/${id}`,
      body,
    }),
  );
  server.registerTool(
    'finance_delete_transaction',
    {
      title: 'Delete transaction',
      description: 'Delete one transaction belonging to the authenticated user.',
      inputSchema: idInput,
      outputSchema,
      annotations: { destructiveHint: true, idempotentHint: true },
    },
    async ({ id }) => run('finance_delete_transaction', { service: 'finance', method: 'DELETE', path: `/v1/transactions/${id}` }),
  );

  server.registerTool(
    'budgets_list',
    {
      title: 'List budgets',
      description: 'List budgets belonging to the authenticated user, including spending and remaining amounts.',
      inputSchema: emptyInput,
      outputSchema,
      annotations: { readOnlyHint: true },
    },
    async () => run('budgets_list', { service: 'budgets', method: 'GET', path: '/v1/budgets' }),
  );
  server.registerTool(
    'budgets_upsert',
    {
      title: 'Create or update budget',
      description: 'Create a budget, or update an existing budget when its id is supplied.',
      inputSchema: budgetUpsertInput,
      outputSchema,
    },
    async (input) => run('budgets_upsert', { service: 'budgets', method: 'POST', path: '/v1/budgets', body: input }),
  );
  server.registerTool(
    'budgets_patch',
    {
      title: 'Patch budget',
      description: 'Partially update a budget.',
      inputSchema: idInput.extend(budgetPatchInput.shape).refine(
        ({ id, ...fields }) => id.length > 0 && Object.keys(fields).length > 0,
        'Provide at least one budget field.',
      ),
      outputSchema,
    },
    async ({ id, ...body }) => run('budgets_patch', {
      service: 'budgets',
      method: 'PATCH',
      path: `/v1/budgets/${id}`,
      body,
    }),
  );
  server.registerTool(
    'budgets_delete',
    {
      title: 'Delete budget',
      description: 'Delete one budget belonging to the authenticated user.',
      inputSchema: idInput,
      outputSchema,
      annotations: { destructiveHint: true, idempotentHint: true },
    },
    async ({ id }) => run('budgets_delete', { service: 'budgets', method: 'DELETE', path: `/v1/budgets/${id}` }),
  );

  server.registerTool(
    'notifications_list',
    {
      title: 'List notifications',
      description: 'List notifications belonging to the authenticated user.',
      inputSchema: emptyInput,
      outputSchema,
      annotations: { readOnlyHint: true },
    },
    async () => run('notifications_list', { service: 'notifications', method: 'GET', path: '/v1/notifications' }),
  );
  server.registerTool(
    'notifications_mark_read',
    {
      title: 'Mark notification as read',
      description: 'Mark one notification belonging to the authenticated user as read.',
      inputSchema: idInput,
      outputSchema,
    },
    async ({ id }) => run('notifications_mark_read', {
      service: 'notifications',
      method: 'PATCH',
      path: `/v1/notifications/${id}/read`,
    }),
  );

  return server;
}

async function runApiTool(
  name: string,
  services: BackendServiceApps,
  token: string,
  call: ApiCall,
) {
  try {
    const result = await callApi(services, token, call);
    const structuredContent = { result };
    return {
      content: [{ type: 'text' as const, text: JSON.stringify(structuredContent) }],
      structuredContent,
    };
  } catch (error) {
    const detail = error instanceof BackendApiError
      ? { code: error.code, message: error.message }
      : { code: 'BACKEND_ERROR', message: 'The backend operation failed.' };
    console.error(`MCP tool ${name} failed.`, error);
    return {
      content: [{ type: 'text' as const, text: JSON.stringify(detail) }],
      isError: true as const,
    };
  }
}

async function callApi(
  services: BackendServiceApps,
  token: string,
  call: ApiCall,
): Promise<unknown> {
  const response = await services[call.service].inject({
    method: call.method,
    url: call.path,
    headers: {
      authorization: `Bearer ${token}`,
      ...call.headers,
    },
    payload: call.body,
  });
  const envelope = JSON.parse(response.payload) as {
    success?: unknown;
    data?: unknown;
    error?: { code?: unknown; message?: unknown };
  };
  if (
    response.statusCode < 200 ||
    response.statusCode >= 300 ||
    envelope.success !== true
  ) {
    throw new BackendApiError(
      typeof envelope.error?.code === 'string'
        ? envelope.error.code
        : 'BACKEND_ERROR',
      typeof envelope.error?.message === 'string'
        ? envelope.error.message
        : 'The backend request failed.',
    );
  }
  return envelope.data;
}

function withQuery(
  path: string,
  values: object,
): string {
  const query = new URLSearchParams();
  for (const [key, value] of Object.entries(values)) {
    if (typeof value === 'string') query.set(key, value);
  }
  const encoded = query.toString();
  return encoded.length === 0 ? path : `${path}?${encoded}`;
}

class BackendApiError extends Error {
  constructor(
    readonly code: string,
    message: string,
  ) {
    super(message);
    this.name = 'BackendApiError';
  }
}
