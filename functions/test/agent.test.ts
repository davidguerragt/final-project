import { describe, expect, it } from 'vitest';

import {
  buildApprovedToolArguments,
  filterReadOnlyMcpTools,
} from '../src/modules/agent/agent';

describe('AI agent MCP permissions', () => {
  it('only gives read-only MCP tools to the model', () => {
    const tools = [
      { __action: { name: 'backend/finance_list_accounts' } },
      { __action: { name: 'backend/finance_upsert_transaction' } },
      { __action: { name: 'backend/users_delete_account' } },
    ];

    expect(filterReadOnlyMcpTools(tools)).toEqual([tools[0]]);
  });

  it('requires a separate exact confirmation for account deletion', () => {
    const modelArguments = { confirmation: 'DELETE ACCOUNT' };

    expect(() =>
      buildApprovedToolArguments(
        'users_delete_account',
        modelArguments,
        undefined,
      ),
    ).toThrow('Type DELETE ACCOUNT to confirm permanent account deletion.');
    expect(
      buildApprovedToolArguments(
        'users_delete_account',
        modelArguments,
        'DELETE ACCOUNT',
      ),
    ).toEqual(modelArguments);
  });

  it('rejects action names that are not on the MCP write allowlist', () => {
    expect(() =>
      buildApprovedToolArguments(
        'finance_list_accounts',
        {},
        undefined,
      ),
    ).toThrow('The proposed action is invalid.');
  });
});
