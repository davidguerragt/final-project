import { getDataConnect } from 'firebase-admin/data-connect';

import { connectorConfig } from '@optio/sql-connect-admin';

export function getSqlConnect() {
  return getDataConnect(connectorConfig);
}
