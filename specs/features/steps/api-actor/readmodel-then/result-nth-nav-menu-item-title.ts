import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 個選單項目的標題應為 {string}', async function (this: CustomWorld, index: number, expectedTitle: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  const actualIndex = index - 1;
  assert.ok(actualIndex >= 0 && actualIndex < items.length, `索引 ${index} 超出範圍（共 ${items.length} 個）`);
  const item = items[actualIndex];
  const titleField = item.title;
  const actualTitle = typeof titleField === 'string'
    ? titleField
    : (titleField as Record<string, unknown>)?.rendered;
  assert.strictEqual(actualTitle, expectedTitle, `第 ${index} 個選單項目的標題不正確：預期 "${expectedTitle}"，實際 "${actualTitle}"`);
});
