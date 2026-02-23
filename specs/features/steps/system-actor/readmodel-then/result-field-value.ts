import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * [事件風暴部位: ReadModel - QueryResult]
 * 參考 System-ReadModel-Handler.md
 */
function getNested(obj: Record<string, unknown>, path: string): unknown {
  const parts = path.split('.');
  let cur: unknown = obj;
  for (const p of parts) {
    cur = (cur as Record<string, unknown>)?.[p];
  }
  return cur;
}

Then('查詢結果的 {word} 應為 {string}', async function (this: CustomWorld, field: string, expected: string) {
  const data = this.queryResult ?? this.lastResult;
  assert.ok(data, '沒有查詢結果');
  const obj = data as Record<string, unknown>;
  const value = field.includes('.') ? getNested(obj, field) : obj[field];
  const valueStr = value instanceof Date ? value.toISOString() : String(value ?? '');
  const resolvedExpected = this.ids.get(expected) ?? expected;
  assert.strictEqual(valueStr, resolvedExpected, `欄位 "${field}" 不正確：預期 "${resolvedExpected}"，實際 "${valueStr}"`);
});
