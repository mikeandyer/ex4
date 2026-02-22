import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('錯誤訊息應為 {string}', async function (this: CustomWorld, expectedMessage: string) {
  if (this.lastError) {
    // System-Actor path: check lastError message
    assert.strictEqual(
      this.lastError.message,
      expectedMessage,
      `錯誤訊息不正確：預期 "${expectedMessage}"，實際 "${this.lastError.message}"`,
    );
    return;
  }

  // API-Actor path: check queryResult
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const actual = data.message ?? data.code;
  assert.strictEqual(String(actual), expectedMessage, `錯誤訊息不正確：預期 "${expectedMessage}"，實際 "${actual}"`);
});
