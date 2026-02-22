import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中 name 為 {string} 的區塊類型 {word} 應為 {string}', async function (this: CustomWorld, blockTypeName: string, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const items = this.queryResult as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  const blockType = items.find((item) => item.name === blockTypeName);
  assert.ok(blockType, `查詢結果中未找到 name 為 "${blockTypeName}" 的區塊類型`);
  assert.strictEqual(String(blockType[field]), expected, `區塊類型 "${blockTypeName}" 的 ${field} 不正確：預期 "${expected}"，實際 "${blockType[field]}"`);
});
