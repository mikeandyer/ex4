import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 筆修訂版本的標題應為 {string}', async function (this: CustomWorld, index: number, expectedTitle: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.ok(items.length >= index, `查詢結果只有 ${items.length} 筆，無法取第 ${index} 筆`);
  const revision = items[index - 1];
  const title = revision.title as Record<string, unknown>;
  assert.strictEqual(title.rendered, expectedTitle, `第 ${index} 筆修訂版本的標題不正確：預期 "${expectedTitle}"，實際 "${title.rendered}"`);
});
