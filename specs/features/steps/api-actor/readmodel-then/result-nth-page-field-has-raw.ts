import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中第 {int} 個頁面的 {word} 應包含 raw 欄位', async function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.ok(index >= 1 && index <= items.length, `索引 ${index} 超出範圍（共 ${items.length} 個）`);
  const page = items[index - 1];
  const fieldValue = page[field] as Record<string, unknown> | undefined;
  assert.ok(fieldValue, `第 ${index} 個頁面不包含 "${field}" 欄位`);
  assert.ok(
    typeof fieldValue === 'object' && 'raw' in fieldValue,
    `第 ${index} 個頁面的 "${field}" 不包含 raw 欄位，實際值為 ${JSON.stringify(fieldValue)}`
  );
});
