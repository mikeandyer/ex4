import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 個頁面的標題應為 {string}', async function (this: CustomWorld, index: number, expectedTitle: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.ok(index >= 1 && index <= items.length, `索引 ${index} 超出範圍（共 ${items.length} 個頁面）`);
  const page = items[index - 1];
  const title = page.title as Record<string, unknown>;
  assert.strictEqual(title.rendered, expectedTitle, `第 ${index} 個頁面標題不正確：預期 "${expectedTitle}"，實際 "${title.rendered}"`);
});
