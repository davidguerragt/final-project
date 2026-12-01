import { PrismaClient } from './generated/prisma/client';
import { PrismaPg } from '@prisma/adapter-pg';
import { initializeApp } from 'firebase-admin/app';
import { setGlobalOptions } from 'firebase-functions/v2';
import { onRequest } from 'firebase-functions/v2/https';
import { defineSecret } from 'firebase-functions/params';
import type { FastifyInstance } from 'fastify';

import { createAuthServiceApp } from './modules/auth/app';
import { createBudgetServiceApp } from './modules/budgets/app';
import { createFinanceServiceApp } from './modules/finance/app';
import { createNotificationServiceApp } from './modules/notifications/app';
import { createUserServiceApp } from './modules/users/app';
import { FirebaseAuthGateway } from './infrastructure/firebase_auth';

initializeApp();
setGlobalOptions({ region: 'us-central1', maxInstances: 10 });

const databaseUrl = defineSecret('DATABASE_URL');
const authGateway = new FirebaseAuthGateway();

function bindService(
  createApp: (prisma: PrismaClient, auth: FirebaseAuthGateway) => FastifyInstance,
) {
  let prisma: PrismaClient | undefined;
  let app: FastifyInstance | undefined;

  return onRequest(
    { secrets: [databaseUrl], timeoutSeconds: 60 },
    async (request, response) => {
      try {
        if (prisma === undefined) {
          prisma = new PrismaClient({
            adapter: new PrismaPg({ connectionString: databaseUrl.value() }),
          });
        }
        app ??= createApp(prisma, authGateway);
        await app.ready();
        app.server.emit('request', request, response);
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
