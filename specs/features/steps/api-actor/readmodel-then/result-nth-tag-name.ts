import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('第 {int} 個標籤的名稱應為 {string}', async function (this: CustomWorld, nth: number, expectedName: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as unknown;
  const items = Array.isArray(data) ? data : (data as Record<string, unknown>)?.items ?? data;
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  const item = items[nth - 1];
  assert.ok(item, `第 ${nth} 個標籤不存在`);
  assert.strictEqual(item['name'], expectedName, `標籤名稱不正確：預期 '${expectedName}'，實際 '${item['name']}'`);
});
