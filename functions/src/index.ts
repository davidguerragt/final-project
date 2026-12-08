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
import { forwardToFastify } from './shared/fastify_adapter';
import { FirebaseAuthGateway } from './infrastructure/firebase_auth';

initializeApp();
setGlobalOptions({ region: 'us-east4', maxInstances: 10 });

const sqlConnect = getSqlConnect();
const authGateway = new FirebaseAuthGateway();

function bindService(
  createApp: (dc: DataConnect, auth: FirebaseAuthGateway) => FastifyInstance,
) {
  let app: FastifyInstance | undefined;

  return onRequest(
    { timeoutSeconds: 60 },
    async (request, response) => {
      try {
        app ??= createApp(sqlConnect, authGateway);
        await app.ready();
        const headers: Record<string, string | string[]> = {};
        for (const [name, value] of Object.entries(request.headers)) {
          if (value !== undefined) headers[name] = value;
        }
        await forwardToFastify(
          app,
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
}

export const authService = bindService(createAuthServiceApp);
export const userService = bindService(createUserServiceApp);
export const financeService = bindService(createFinanceServiceApp);
export const budgetService = bindService(createBudgetServiceApp);
export const notificationService = bindService(createNotificationServiceApp);
