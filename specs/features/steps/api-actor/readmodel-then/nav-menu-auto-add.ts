import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導覽選單的 auto_add 應為 {word}', async function (this: CustomWorld, expectedAutoAdd: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const expected = expectedAutoAdd === 'true';
  assert.strictEqual(data.auto_add, expected, `導覽選單的 auto_add 不正確：預期 ${expected}，實際 ${data.auto_add}`);
});
