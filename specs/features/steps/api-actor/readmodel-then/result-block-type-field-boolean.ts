import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(/^查詢結果中 name 為 "([^"]*)" 的區塊類型 (\S+) 應為 (true|false)$/, async function (this: CustomWorld, blockTypeName: string, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const items = this.queryResult as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  const blockType = items.find((item) => item.name === blockTypeName);
  assert.ok(blockType, `查詢結果中未找到 name 為 "${blockTypeName}" 的區塊類型`);
  const expectedBool = expected === 'true';
  assert.strictEqual(blockType[field], expectedBool, `區塊類型 "${blockTypeName}" 的 ${field} 不正確：預期 ${expectedBool}，實際 ${blockType[field]}`);
});
