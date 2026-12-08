import { initializeApp } from 'firebase-admin/app';
import { setGlobalOptions } from 'firebase-functions/v2';
import { onRequest } from 'firebase-functions/v2/https';
import type { DataConnect } from 'firebase-admin/data-connect';
import type { FastifyInstance } from 'fastify';

import { getSqlConnect } from './infrastructure/sql_connect';
import { createAuthServiceApp } from './modules/auth/app';
import { createBudgetServiceApp } from './modules/budgets/app';
import { createFinanceServiceApp } from './modules/finance/app';
import { createNotificationServiceApp } from './modules/notifications/app';
import { createUserServiceApp } from './modules/users/app';
import { createAgentFunctions } from './modules/agent/agent';
import { createMcpFunction } from './modules/mcp/http';
import type { BackendServiceApps } from './modules/mcp/server';
import { forwardToFastify } from './shared/fastify_adapter';
import { FirebaseAuthGateway } from './infrastructure/firebase_auth';

initializeApp();
setGlobalOptions({ region: 'us-east4', maxInstances: 10 });

const sqlConnect = getSqlConnect();
const authGateway = new FirebaseAuthGateway();
const authServiceBinding = bindService(createAuthServiceApp);
const userServiceBinding = bindService(createUserServiceApp);
const financeServiceBinding = bindService(createFinanceServiceApp);
const budgetServiceBinding = bindService(createBudgetServiceApp);
const notificationServiceBinding = bindService(createNotificationServiceApp);
let mcpServiceApps: BackendServiceApps | undefined;

export const authService = authServiceBinding.handler;
export const userService = userServiceBinding.handler;
export const financeService = financeServiceBinding.handler;
export const budgetService = budgetServiceBinding.handler;
export const notificationService = notificationServiceBinding.handler;
export const mcpService = createMcpFunction(authGateway, getMcpServiceApps);
const agentFunctions = createAgentFunctions({
  authGateway,
  dataConnect: sqlConnect,
});
export const agentChatHttp = agentFunctions.chat;
export const agentApproveActionHttp = agentFunctions.approveAction;
export const agentRejectActionHttp = agentFunctions.rejectAction;

function getMcpServiceApps(): BackendServiceApps {
  if (mcpServiceApps !== undefined) return mcpServiceApps;
  mcpServiceApps = {
    auth: authServiceBinding.getApp(),
    users: userServiceBinding.getApp(),
    finance: financeServiceBinding.getApp(),
    budgets: budgetServiceBinding.getApp(),
    notifications: notificationServiceBinding.getApp(),
  };
  return mcpServiceApps;
}

function bindService(
  createApp: (dc: DataConnect, auth: FirebaseAuthGateway) => FastifyInstance,
) {
  let app: FastifyInstance | undefined;

  const getApp = () => {
    app ??= createApp(sqlConnect, authGateway);
    return app;
  };
  const handler = onRequest(
    { timeoutSeconds: 60 },
    async (request, response) => {
      try {
        const serviceApp = getApp();
        await serviceApp.ready();
        const headers: Record<string, string | string[]> = {};
        for (const [name, value] of Object.entries(request.headers)) {
          if (value !== undefined) headers[name] = value;
        }
        await forwardToFastify(
          serviceApp,
          {
            method: request.method,
            url: request.originalUrl,
            headers,
            rawBody: request.rawBody,
          },
          response,
        );
      } catch (error) {
        console.error('Failed to initialize the backend service.', error);
        if (!response.headersSent) {
          response.status(500).json({
            success: false,
            error: {
              code: 'SERVICE_INITIALIZATION_FAILED',
              message: 'The service could not be initialized.',
            },
          });
        }
      }
    },
  );
  return { handler, getApp };
}
