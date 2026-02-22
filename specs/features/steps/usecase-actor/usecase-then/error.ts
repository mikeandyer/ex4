// UseCase-Then Pattern D: 錯誤傳遞驗證
// Handler: prompts/usecase-actor/e2e-usecase-actor/handlers/UseCase-Then-Handler.core.md
//
// 匹配步驟：
//   Then 錯誤向上傳遞

import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('錯誤向上傳遞', async function (this: CustomWorld) {
  assert.notEqual(this.lastError, null, 'Expected an error to be propagated');
  assert.ok(this.lastError instanceof Error, 'Expected error to be an Error instance');
  assert.equal(this.lastResult, null, 'Expected no result when error propagated');
  // 確保錯誤來自 Domain Service，不是 UseCase 骨架的 "Not implemented"
  assert.ok(
    !this.lastError!.message.includes('Not implemented'),
    `Expected Domain Service error, got UseCase skeleton error: "${this.lastError!.message}"`,
  );
});
