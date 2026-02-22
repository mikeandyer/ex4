// UseCase-Then Pattern B: 結果回傳驗證
// Handler: prompts/usecase-actor/e2e-usecase-actor/handlers/UseCase-Then-Handler.core.md

import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('回傳 Domain Service 的結果', async function (this: CustomWorld) {
  assert.notEqual(this.lastResult, null, 'Expected a result');
  assert.equal(this.lastError, null, 'Expected no error');
});

Then('回傳 Domain Service 的結果（不含 password 明文）', async function (this: CustomWorld) {
  assert.notEqual(this.lastResult, null, 'Expected a result');
  assert.equal(this.lastError, null, 'Expected no error');
  const result = this.lastResult as Record<string, unknown>;
  assert.ok(!('password' in result), 'Result should not contain password field');
});

Then('回傳 Domain Service 的結果（含 password 明文，僅此次）', async function (this: CustomWorld) {
  assert.notEqual(this.lastResult, null, 'Expected a result');
  assert.equal(this.lastError, null, 'Expected no error');
  const result = this.lastResult as Record<string, unknown>;
  assert.ok('password' in result, 'Result should contain password field');
});

Then('回傳 Domain Service 的結果：\\{ deleted: true }', async function (this: CustomWorld) {
  assert.equal(this.lastError, null, 'Expected no error');
  const result = this.lastResult as Record<string, unknown>;
  assert.equal(result.deleted, true);
});

Then('回傳 Domain Service 的結果：\\{ deleted: true, count: N }', async function (this: CustomWorld) {
  assert.equal(this.lastError, null, 'Expected no error');
  const result = this.lastResult as Record<string, unknown>;
  assert.equal(result.deleted, true);
  assert.equal(typeof result.count, 'number');
  assert.ok((result.count as number) > 0, 'count should be > 0');
});

Then('回傳 Domain Service 的結果：\\{ deleted: true, count: 0 }', async function (this: CustomWorld) {
  assert.equal(this.lastError, null, 'Expected no error');
  const result = this.lastResult as Record<string, unknown>;
  assert.equal(result.deleted, true);
  assert.equal(result.count, 0);
});
