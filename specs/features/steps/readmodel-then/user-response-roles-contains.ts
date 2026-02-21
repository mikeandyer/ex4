import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('用戶的 roles 應包含 {string}', async function (this: CustomWorld, role: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const result = this.queryResult as Record<string, unknown>;
  const roles = result['roles'] as string[];
  assert.ok(Array.isArray(roles), '用戶的 roles 應為陣列');
  assert.ok(
    roles.some(r => r.toLowerCase() === role.toLowerCase()),
    `用戶的 roles 應包含 "${role}"，實際為 ${JSON.stringify(roles)}`
  );
});
