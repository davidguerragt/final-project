import { ConnectorConfig, DataConnect, OperationOptions, ExecuteOperationResponse } from 'firebase-admin/data-connect';

export const connectorConfig: ConnectorConfig;

export type TimestampString = string;
export type UUIDString = string;
export type Int64String = string;
export type DateString = string;


export interface Account_Key {
  id: UUIDString;
  __typename?: 'Account_Key';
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

export interface User_Key {
  id: string;
  __typename?: 'User_Key';
}

/** Generated Node Admin SDK operation action function for the 'BackendHealthCheck' Query. Allow users to execute without passing in DataConnect. */
export function backendHealthCheck(dc: DataConnect, options?: OperationOptions): Promise<ExecuteOperationResponse<BackendHealthCheckData>>;
/** Generated Node Admin SDK operation action function for the 'BackendHealthCheck' Query. Allow users to pass in custom DataConnect instances. */
export function backendHealthCheck(options?: OperationOptions): Promise<ExecuteOperationResponse<BackendHealthCheckData>>;

