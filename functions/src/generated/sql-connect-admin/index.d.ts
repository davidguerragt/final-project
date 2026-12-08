import { ConnectorConfig, DataConnect, OperationOptions, ExecuteOperationResponse } from 'firebase-admin/data-connect';

export const connectorConfig: ConnectorConfig;

export type TimestampString = string;
export type UUIDString = string;
export type Int64String = string;
export type DateString = string;

export enum AccountType {
  CASH = "CASH",
  BANK = "BANK",
}
export enum AgentActionStatus {
  PENDING = "PENDING",
  EXECUTING = "EXECUTING",
}
export enum BudgetPeriod {
  WEEKLY = "WEEKLY",
  MONTHLY = "MONTHLY",
  YEARLY = "YEARLY",
}
export enum CategoryType {
  INCOME = "INCOME",
  EXPENSE = "EXPENSE",
  BOTH = "BOTH",
}
export enum NotificationType {
  BUDGET_LIMIT_REACHED = "BUDGET_LIMIT_REACHED",
}
export enum TransactionType {
  INCOME = "INCOME",
  EXPENSE = "EXPENSE",
}

export interface Account_Key {
  id: UUIDString;
  __typename?: 'Account_Key';
}

export interface AgentConversation_Key {
  userId: string;
  __typename?: 'AgentConversation_Key';
}

export interface BackendHealthCheckData {
  users: ({
    id: string;
  } & User_Key)[];
}

export interface Budget_Key {
  id: UUIDString;
  __typename?: 'Budget_Key';
}

export interface Category_Key {
  id: UUIDString;
  __typename?: 'Category_Key';
}

export interface ClaimAgentActionData {
  agentConversation_updateMany: number;
}

export interface ClaimAgentActionVariables {
  userId: string;
  actionId: string;
  now: TimestampString;
}

export interface DeleteAccountData {
  account_delete?: Account_Key | null;
}

export interface DeleteAccountVariables {
  id: UUIDString;
}

export interface DeleteBudgetData {
  budget_delete?: Budget_Key | null;
}

export interface DeleteBudgetVariables {
  id: UUIDString;
}

export interface DeleteCategoryData {
  category_delete?: Category_Key | null;
}

export interface DeleteCategoryVariables {
  id: UUIDString;
}

export interface DeleteTransactionData {
  transaction_delete?: Transaction_Key | null;
}

export interface DeleteTransactionVariables {
  id: UUIDString;
}

export interface DeleteUserData {
  agentConversation_delete?: AgentConversation_Key | null;
  transaction_deleteMany: number;
  budget_deleteMany: number;
  notification_deleteMany: number;
  profile_deleteMany: number;
  account_deleteMany: number;
  category_deleteMany: number;
  user_delete?: User_Key | null;
}

export interface DeleteUserVariables {
  id: string;
}

export interface GetAccountData {
  account?: {
    id: UUIDString;
    userId: string;
    name: string;
    type: AccountType;
    initialBalanceMinor: Int64String;
    currencyCode: string;
    bankName?: string | null;
    createdAt: TimestampString;
    updatedAt: TimestampString;
    transactions_on_account: ({
      type: TransactionType;
      amountMinor: Int64String;
    })[];
  } & Account_Key;
}

export interface GetAccountVariables {
  id: UUIDString;
}

export interface GetAgentConversationData {
  agentConversation?: {
    userId: string;
    summary: string;
    pendingActionId?: string | null;
    pendingAction?: string | null;
    pendingActionStatus?: AgentActionStatus | null;
    pendingActionExpiresAt?: TimestampString | null;
    updatedAt: TimestampString;
  } & AgentConversation_Key;
}

export interface GetAgentConversationVariables {
  userId: string;
}

export interface GetBudgetData {
  budget?: {
    id: UUIDString;
    userId: string;
    categoryId: UUIDString;
    limitMinor: Int64String;
    period: BudgetPeriod;
    createdAt: TimestampString;
    updatedAt: TimestampString;
    category: {
      id: UUIDString;
      userId: string;
      name: string;
    } & Category_Key;
  } & Budget_Key;
}

export interface GetBudgetVariables {
  id: UUIDString;
}

export interface GetCategoryData {
  category?: {
    id: UUIDString;
    userId: string;
    name: string;
    description: string;
    type: CategoryType;
    createdAt: TimestampString;
    updatedAt: TimestampString;
  } & Category_Key;
}

export interface GetCategoryVariables {
  id: UUIDString;
}

export interface GetNotificationByDedupeKeyData {
  notifications: ({
    id: UUIDString;
    userId: string;
    type: NotificationType;
    title: string;
    body: string;
    metadata: unknown;
    dedupeKey: string;
    readAt?: TimestampString | null;
    createdAt: TimestampString;
  } & Notification_Key)[];
}

export interface GetNotificationByDedupeKeyVariables {
  dedupeKey: string;
}

export interface GetNotificationData {
  notification?: {
    id: UUIDString;
    userId: string;
    type: NotificationType;
    title: string;
    body: string;
    metadata: unknown;
    dedupeKey: string;
    readAt?: TimestampString | null;
    createdAt: TimestampString;
  } & Notification_Key;
}

export interface GetNotificationVariables {
  id: UUIDString;
}

export interface GetTransactionData {
  transaction?: {
    id: UUIDString;
    accountId: UUIDString;
    categoryId: UUIDString;
    type: TransactionType;
    amountMinor: Int64String;
    date: TimestampString;
    description: string;
    createdAt: TimestampString;
    updatedAt: TimestampString;
    account: {
      id: UUIDString;
      userId: string;
      name: string;
    } & Account_Key;
    category: {
      id: UUIDString;
      userId: string;
      name: string;
      type: CategoryType;
    } & Category_Key;
  } & Transaction_Key;
}

export interface GetTransactionVariables {
  id: UUIDString;
}

export interface GetUserData {
  user?: {
    id: string;
    email: string;
    createdAt: TimestampString;
    updatedAt: TimestampString;
    profile?: {
      userId: string;
      firstName: string;
      lastName: string;
      phone?: string | null;
      address?: string | null;
      language: string;
      updatedAt: TimestampString;
    } & Profile_Key;
  } & User_Key;
}

export interface GetUserVariables {
  id: string;
}

export interface InsertAccountData {
  account_insert: Account_Key;
}

export interface InsertAccountVariables {
  id: UUIDString;
  userId: string;
  name: string;
  type: AccountType;
  initialBalanceMinor: Int64String;
  currencyCode: string;
  bankName?: string | null;
}

export interface InsertBudgetData {
  budget_insert: Budget_Key;
}

export interface InsertBudgetVariables {
  id: UUIDString;
  userId: string;
  categoryId: UUIDString;
  limitMinor: Int64String;
  period: BudgetPeriod;
}

export interface InsertCategoryData {
  category_insert: Category_Key;
}

export interface InsertCategoryVariables {
  id: UUIDString;
  userId: string;
  name: string;
  description: string;
  type: CategoryType;
}

export interface InsertNotificationData {
  notification_insert: Notification_Key;
}

export interface InsertNotificationVariables {
  userId: string;
  type: NotificationType;
  title: string;
  body: string;
  metadata: unknown;
  dedupeKey: string;
}

export interface InsertTransactionData {
  transaction_insert: Transaction_Key;
}

export interface InsertTransactionVariables {
  id: UUIDString;
  accountId: UUIDString;
  categoryId: UUIDString;
  type: TransactionType;
  amountMinor: Int64String;
  date: TimestampString;
  description: string;
}

export interface ListAccountsData {
  accounts: ({
    id: UUIDString;
    userId: string;
    name: string;
    type: AccountType;
    initialBalanceMinor: Int64String;
    currencyCode: string;
    bankName?: string | null;
    createdAt: TimestampString;
    updatedAt: TimestampString;
    transactions_on_account: ({
      type: TransactionType;
      amountMinor: Int64String;
    })[];
  } & Account_Key)[];
}

export interface ListAccountsVariables {
  userId: string;
  limit: number;
}

export interface ListBudgetTransactionsData {
  transactions: ({
    amountMinor: Int64String;
  })[];
}

export interface ListBudgetTransactionsVariables {
  userId: string;
  categoryId: UUIDString;
  start: TimestampString;
  end: TimestampString;
  limit: number;
}

export interface ListBudgetsData {
  budgets: ({
    id: UUIDString;
    userId: string;
    categoryId: UUIDString;
    limitMinor: Int64String;
    period: BudgetPeriod;
    createdAt: TimestampString;
    updatedAt: TimestampString;
    category: {
      id: UUIDString;
      userId: string;
      name: string;
    } & Category_Key;
  } & Budget_Key)[];
}

export interface ListBudgetsVariables {
  userId: string;
  limit: number;
}

export interface ListCategoriesData {
  categories: ({
    id: UUIDString;
    userId: string;
    name: string;
    description: string;
    type: CategoryType;
    createdAt: TimestampString;
    updatedAt: TimestampString;
  } & Category_Key)[];
}

export interface ListCategoriesVariables {
  userId: string;
  limit: number;
}

export interface ListNotificationsData {
  notifications: ({
    id: UUIDString;
    userId: string;
    type: NotificationType;
    title: string;
    body: string;
    metadata: unknown;
    dedupeKey: string;
    readAt?: TimestampString | null;
    createdAt: TimestampString;
  } & Notification_Key)[];
}

export interface ListNotificationsVariables {
  userId: string;
  limit: number;
}

export interface ListTransactionsData {
  transactions: ({
    id: UUIDString;
    accountId: UUIDString;
    categoryId: UUIDString;
    type: TransactionType;
    amountMinor: Int64String;
    date: TimestampString;
    description: string;
    createdAt: TimestampString;
    updatedAt: TimestampString;
    account: {
      id: UUIDString;
      userId: string;
      name: string;
    } & Account_Key;
    category: {
      id: UUIDString;
      userId: string;
      name: string;
      type: CategoryType;
    } & Category_Key;
  } & Transaction_Key)[];
}

export interface ListTransactionsVariables {
  userId: string;
  limit: number;
}

export interface Notification_Key {
  id: UUIDString;
  __typename?: 'Notification_Key';
}

export interface Profile_Key {
  userId: string;
  __typename?: 'Profile_Key';
}

export interface Transaction_Key {
  id: UUIDString;
  __typename?: 'Transaction_Key';
}

export interface UpdateAccountData {
  account_update?: Account_Key | null;
}

export interface UpdateAccountVariables {
  id: UUIDString;
  name: string;
  type: AccountType;
  initialBalanceMinor: Int64String;
  currencyCode: string;
  bankName?: string | null;
  now: TimestampString;
}

export interface UpdateBudgetData {
  budget_update?: Budget_Key | null;
}

export interface UpdateBudgetVariables {
  id: UUIDString;
  categoryId: UUIDString;
  limitMinor: Int64String;
  period: BudgetPeriod;
  now: TimestampString;
}

export interface UpdateCategoryData {
  category_update?: Category_Key | null;
}

export interface UpdateCategoryVariables {
  id: UUIDString;
  name: string;
  description: string;
  type: CategoryType;
  now: TimestampString;
}

export interface UpdateNotificationAlertData {
  notification_update?: Notification_Key | null;
}

export interface UpdateNotificationAlertVariables {
  id: UUIDString;
  body: string;
  metadata: unknown;
}

export interface UpdateNotificationReadData {
  notification_update?: Notification_Key | null;
}

export interface UpdateNotificationReadVariables {
  id: UUIDString;
  readAt: TimestampString;
}

export interface UpdateTransactionData {
  transaction_update?: Transaction_Key | null;
}

export interface UpdateTransactionVariables {
  id: UUIDString;
  accountId: UUIDString;
  categoryId: UUIDString;
  type: TransactionType;
  amountMinor: Int64String;
  date: TimestampString;
  description: string;
  now: TimestampString;
}

export interface UpsertAgentConversationData {
  agentConversation_upsert: AgentConversation_Key;
}

export interface UpsertAgentConversationVariables {
  userId: string;
  summary: string;
  pendingActionId?: string | null;
  pendingAction?: string | null;
  pendingActionStatus?: AgentActionStatus | null;
  pendingActionExpiresAt?: TimestampString | null;
  now: TimestampString;
}

export interface UpsertProfileData {
  profile_upsert: Profile_Key;
}

export interface UpsertProfileVariables {
  userId: string;
  firstName: string;
  lastName: string;
  phone?: string | null;
  address?: string | null;
  language: string;
  now: TimestampString;
}

export interface UpsertUserData {
  user_upsert: User_Key;
}

export interface UpsertUserVariables {
  id: string;
  email: string;
  now: TimestampString;
}

export interface User_Key {
  id: string;
  __typename?: 'User_Key';
}

/** Generated Node Admin SDK operation action function for the 'GetUser' Query. Allow users to execute without passing in DataConnect. */
export function getUser(dc: DataConnect, vars: GetUserVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetUserData>>;
/** Generated Node Admin SDK operation action function for the 'GetUser' Query. Allow users to pass in custom DataConnect instances. */
export function getUser(vars: GetUserVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetUserData>>;

/** Generated Node Admin SDK operation action function for the 'UpsertUser' Mutation. Allow users to execute without passing in DataConnect. */
export function upsertUser(dc: DataConnect, vars: UpsertUserVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpsertUserData>>;
/** Generated Node Admin SDK operation action function for the 'UpsertUser' Mutation. Allow users to pass in custom DataConnect instances. */
export function upsertUser(vars: UpsertUserVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpsertUserData>>;

/** Generated Node Admin SDK operation action function for the 'UpsertProfile' Mutation. Allow users to execute without passing in DataConnect. */
export function upsertProfile(dc: DataConnect, vars: UpsertProfileVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpsertProfileData>>;
/** Generated Node Admin SDK operation action function for the 'UpsertProfile' Mutation. Allow users to pass in custom DataConnect instances. */
export function upsertProfile(vars: UpsertProfileVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpsertProfileData>>;

/** Generated Node Admin SDK operation action function for the 'DeleteUser' Mutation. Allow users to execute without passing in DataConnect. */
export function deleteUser(dc: DataConnect, vars: DeleteUserVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<DeleteUserData>>;
/** Generated Node Admin SDK operation action function for the 'DeleteUser' Mutation. Allow users to pass in custom DataConnect instances. */
export function deleteUser(vars: DeleteUserVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<DeleteUserData>>;

/** Generated Node Admin SDK operation action function for the 'GetAgentConversation' Query. Allow users to execute without passing in DataConnect. */
export function getAgentConversation(dc: DataConnect, vars: GetAgentConversationVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetAgentConversationData>>;
/** Generated Node Admin SDK operation action function for the 'GetAgentConversation' Query. Allow users to pass in custom DataConnect instances. */
export function getAgentConversation(vars: GetAgentConversationVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetAgentConversationData>>;

/** Generated Node Admin SDK operation action function for the 'UpsertAgentConversation' Mutation. Allow users to execute without passing in DataConnect. */
export function upsertAgentConversation(dc: DataConnect, vars: UpsertAgentConversationVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpsertAgentConversationData>>;
/** Generated Node Admin SDK operation action function for the 'UpsertAgentConversation' Mutation. Allow users to pass in custom DataConnect instances. */
export function upsertAgentConversation(vars: UpsertAgentConversationVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpsertAgentConversationData>>;

/** Generated Node Admin SDK operation action function for the 'ClaimAgentAction' Mutation. Allow users to execute without passing in DataConnect. */
export function claimAgentAction(dc: DataConnect, vars: ClaimAgentActionVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ClaimAgentActionData>>;
/** Generated Node Admin SDK operation action function for the 'ClaimAgentAction' Mutation. Allow users to pass in custom DataConnect instances. */
export function claimAgentAction(vars: ClaimAgentActionVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ClaimAgentActionData>>;

/** Generated Node Admin SDK operation action function for the 'ListAccounts' Query. Allow users to execute without passing in DataConnect. */
export function listAccounts(dc: DataConnect, vars: ListAccountsVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListAccountsData>>;
/** Generated Node Admin SDK operation action function for the 'ListAccounts' Query. Allow users to pass in custom DataConnect instances. */
export function listAccounts(vars: ListAccountsVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListAccountsData>>;

/** Generated Node Admin SDK operation action function for the 'GetAccount' Query. Allow users to execute without passing in DataConnect. */
export function getAccount(dc: DataConnect, vars: GetAccountVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetAccountData>>;
/** Generated Node Admin SDK operation action function for the 'GetAccount' Query. Allow users to pass in custom DataConnect instances. */
export function getAccount(vars: GetAccountVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetAccountData>>;

/** Generated Node Admin SDK operation action function for the 'InsertAccount' Mutation. Allow users to execute without passing in DataConnect. */
export function insertAccount(dc: DataConnect, vars: InsertAccountVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<InsertAccountData>>;
/** Generated Node Admin SDK operation action function for the 'InsertAccount' Mutation. Allow users to pass in custom DataConnect instances. */
export function insertAccount(vars: InsertAccountVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<InsertAccountData>>;

/** Generated Node Admin SDK operation action function for the 'UpdateAccount' Mutation. Allow users to execute without passing in DataConnect. */
export function updateAccount(dc: DataConnect, vars: UpdateAccountVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateAccountData>>;
/** Generated Node Admin SDK operation action function for the 'UpdateAccount' Mutation. Allow users to pass in custom DataConnect instances. */
export function updateAccount(vars: UpdateAccountVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateAccountData>>;

/** Generated Node Admin SDK operation action function for the 'DeleteAccount' Mutation. Allow users to execute without passing in DataConnect. */
export function deleteAccount(dc: DataConnect, vars: DeleteAccountVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<DeleteAccountData>>;
/** Generated Node Admin SDK operation action function for the 'DeleteAccount' Mutation. Allow users to pass in custom DataConnect instances. */
export function deleteAccount(vars: DeleteAccountVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<DeleteAccountData>>;

/** Generated Node Admin SDK operation action function for the 'ListCategories' Query. Allow users to execute without passing in DataConnect. */
export function listCategories(dc: DataConnect, vars: ListCategoriesVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListCategoriesData>>;
/** Generated Node Admin SDK operation action function for the 'ListCategories' Query. Allow users to pass in custom DataConnect instances. */
export function listCategories(vars: ListCategoriesVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListCategoriesData>>;

/** Generated Node Admin SDK operation action function for the 'GetCategory' Query. Allow users to execute without passing in DataConnect. */
export function getCategory(dc: DataConnect, vars: GetCategoryVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetCategoryData>>;
/** Generated Node Admin SDK operation action function for the 'GetCategory' Query. Allow users to pass in custom DataConnect instances. */
export function getCategory(vars: GetCategoryVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetCategoryData>>;

/** Generated Node Admin SDK operation action function for the 'InsertCategory' Mutation. Allow users to execute without passing in DataConnect. */
export function insertCategory(dc: DataConnect, vars: InsertCategoryVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<InsertCategoryData>>;
/** Generated Node Admin SDK operation action function for the 'InsertCategory' Mutation. Allow users to pass in custom DataConnect instances. */
export function insertCategory(vars: InsertCategoryVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<InsertCategoryData>>;

/** Generated Node Admin SDK operation action function for the 'UpdateCategory' Mutation. Allow users to execute without passing in DataConnect. */
export function updateCategory(dc: DataConnect, vars: UpdateCategoryVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateCategoryData>>;
/** Generated Node Admin SDK operation action function for the 'UpdateCategory' Mutation. Allow users to pass in custom DataConnect instances. */
export function updateCategory(vars: UpdateCategoryVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateCategoryData>>;

/** Generated Node Admin SDK operation action function for the 'DeleteCategory' Mutation. Allow users to execute without passing in DataConnect. */
export function deleteCategory(dc: DataConnect, vars: DeleteCategoryVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<DeleteCategoryData>>;
/** Generated Node Admin SDK operation action function for the 'DeleteCategory' Mutation. Allow users to pass in custom DataConnect instances. */
export function deleteCategory(vars: DeleteCategoryVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<DeleteCategoryData>>;

/** Generated Node Admin SDK operation action function for the 'ListTransactions' Query. Allow users to execute without passing in DataConnect. */
export function listTransactions(dc: DataConnect, vars: ListTransactionsVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListTransactionsData>>;
/** Generated Node Admin SDK operation action function for the 'ListTransactions' Query. Allow users to pass in custom DataConnect instances. */
export function listTransactions(vars: ListTransactionsVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListTransactionsData>>;

/** Generated Node Admin SDK operation action function for the 'GetTransaction' Query. Allow users to execute without passing in DataConnect. */
export function getTransaction(dc: DataConnect, vars: GetTransactionVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetTransactionData>>;
/** Generated Node Admin SDK operation action function for the 'GetTransaction' Query. Allow users to pass in custom DataConnect instances. */
export function getTransaction(vars: GetTransactionVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetTransactionData>>;

/** Generated Node Admin SDK operation action function for the 'ListBudgetTransactions' Query. Allow users to execute without passing in DataConnect. */
export function listBudgetTransactions(dc: DataConnect, vars: ListBudgetTransactionsVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListBudgetTransactionsData>>;
/** Generated Node Admin SDK operation action function for the 'ListBudgetTransactions' Query. Allow users to pass in custom DataConnect instances. */
export function listBudgetTransactions(vars: ListBudgetTransactionsVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListBudgetTransactionsData>>;

/** Generated Node Admin SDK operation action function for the 'InsertTransaction' Mutation. Allow users to execute without passing in DataConnect. */
export function insertTransaction(dc: DataConnect, vars: InsertTransactionVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<InsertTransactionData>>;
/** Generated Node Admin SDK operation action function for the 'InsertTransaction' Mutation. Allow users to pass in custom DataConnect instances. */
export function insertTransaction(vars: InsertTransactionVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<InsertTransactionData>>;

/** Generated Node Admin SDK operation action function for the 'UpdateTransaction' Mutation. Allow users to execute without passing in DataConnect. */
export function updateTransaction(dc: DataConnect, vars: UpdateTransactionVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateTransactionData>>;
/** Generated Node Admin SDK operation action function for the 'UpdateTransaction' Mutation. Allow users to pass in custom DataConnect instances. */
export function updateTransaction(vars: UpdateTransactionVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateTransactionData>>;

/** Generated Node Admin SDK operation action function for the 'DeleteTransaction' Mutation. Allow users to execute without passing in DataConnect. */
export function deleteTransaction(dc: DataConnect, vars: DeleteTransactionVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<DeleteTransactionData>>;
/** Generated Node Admin SDK operation action function for the 'DeleteTransaction' Mutation. Allow users to pass in custom DataConnect instances. */
export function deleteTransaction(vars: DeleteTransactionVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<DeleteTransactionData>>;

/** Generated Node Admin SDK operation action function for the 'ListBudgets' Query. Allow users to execute without passing in DataConnect. */
export function listBudgets(dc: DataConnect, vars: ListBudgetsVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListBudgetsData>>;
/** Generated Node Admin SDK operation action function for the 'ListBudgets' Query. Allow users to pass in custom DataConnect instances. */
export function listBudgets(vars: ListBudgetsVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListBudgetsData>>;

/** Generated Node Admin SDK operation action function for the 'GetBudget' Query. Allow users to execute without passing in DataConnect. */
export function getBudget(dc: DataConnect, vars: GetBudgetVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetBudgetData>>;
/** Generated Node Admin SDK operation action function for the 'GetBudget' Query. Allow users to pass in custom DataConnect instances. */
export function getBudget(vars: GetBudgetVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetBudgetData>>;

/** Generated Node Admin SDK operation action function for the 'InsertBudget' Mutation. Allow users to execute without passing in DataConnect. */
export function insertBudget(dc: DataConnect, vars: InsertBudgetVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<InsertBudgetData>>;
/** Generated Node Admin SDK operation action function for the 'InsertBudget' Mutation. Allow users to pass in custom DataConnect instances. */
export function insertBudget(vars: InsertBudgetVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<InsertBudgetData>>;

/** Generated Node Admin SDK operation action function for the 'UpdateBudget' Mutation. Allow users to execute without passing in DataConnect. */
export function updateBudget(dc: DataConnect, vars: UpdateBudgetVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateBudgetData>>;
/** Generated Node Admin SDK operation action function for the 'UpdateBudget' Mutation. Allow users to pass in custom DataConnect instances. */
export function updateBudget(vars: UpdateBudgetVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateBudgetData>>;

/** Generated Node Admin SDK operation action function for the 'DeleteBudget' Mutation. Allow users to execute without passing in DataConnect. */
export function deleteBudget(dc: DataConnect, vars: DeleteBudgetVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<DeleteBudgetData>>;
/** Generated Node Admin SDK operation action function for the 'DeleteBudget' Mutation. Allow users to pass in custom DataConnect instances. */
export function deleteBudget(vars: DeleteBudgetVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<DeleteBudgetData>>;

/** Generated Node Admin SDK operation action function for the 'ListNotifications' Query. Allow users to execute without passing in DataConnect. */
export function listNotifications(dc: DataConnect, vars: ListNotificationsVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListNotificationsData>>;
/** Generated Node Admin SDK operation action function for the 'ListNotifications' Query. Allow users to pass in custom DataConnect instances. */
export function listNotifications(vars: ListNotificationsVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListNotificationsData>>;

/** Generated Node Admin SDK operation action function for the 'GetNotification' Query. Allow users to execute without passing in DataConnect. */
export function getNotification(dc: DataConnect, vars: GetNotificationVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetNotificationData>>;
/** Generated Node Admin SDK operation action function for the 'GetNotification' Query. Allow users to pass in custom DataConnect instances. */
export function getNotification(vars: GetNotificationVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetNotificationData>>;

/** Generated Node Admin SDK operation action function for the 'GetNotificationByDedupeKey' Query. Allow users to execute without passing in DataConnect. */
export function getNotificationByDedupeKey(dc: DataConnect, vars: GetNotificationByDedupeKeyVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetNotificationByDedupeKeyData>>;
/** Generated Node Admin SDK operation action function for the 'GetNotificationByDedupeKey' Query. Allow users to pass in custom DataConnect instances. */
export function getNotificationByDedupeKey(vars: GetNotificationByDedupeKeyVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<GetNotificationByDedupeKeyData>>;

/** Generated Node Admin SDK operation action function for the 'InsertNotification' Mutation. Allow users to execute without passing in DataConnect. */
export function insertNotification(dc: DataConnect, vars: InsertNotificationVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<InsertNotificationData>>;
/** Generated Node Admin SDK operation action function for the 'InsertNotification' Mutation. Allow users to pass in custom DataConnect instances. */
export function insertNotification(vars: InsertNotificationVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<InsertNotificationData>>;

/** Generated Node Admin SDK operation action function for the 'UpdateNotificationAlert' Mutation. Allow users to execute without passing in DataConnect. */
export function updateNotificationAlert(dc: DataConnect, vars: UpdateNotificationAlertVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateNotificationAlertData>>;
/** Generated Node Admin SDK operation action function for the 'UpdateNotificationAlert' Mutation. Allow users to pass in custom DataConnect instances. */
export function updateNotificationAlert(vars: UpdateNotificationAlertVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateNotificationAlertData>>;

/** Generated Node Admin SDK operation action function for the 'UpdateNotificationRead' Mutation. Allow users to execute without passing in DataConnect. */
export function updateNotificationRead(dc: DataConnect, vars: UpdateNotificationReadVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateNotificationReadData>>;
/** Generated Node Admin SDK operation action function for the 'UpdateNotificationRead' Mutation. Allow users to pass in custom DataConnect instances. */
export function updateNotificationRead(vars: UpdateNotificationReadVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateNotificationReadData>>;

/** Generated Node Admin SDK operation action function for the 'BackendHealthCheck' Query. Allow users to execute without passing in DataConnect. */
export function backendHealthCheck(dc: DataConnect, options?: OperationOptions): Promise<ExecuteOperationResponse<BackendHealthCheckData>>;
/** Generated Node Admin SDK operation action function for the 'BackendHealthCheck' Query. Allow users to pass in custom DataConnect instances. */
export function backendHealthCheck(options?: OperationOptions): Promise<ExecuteOperationResponse<BackendHealthCheckData>>;

