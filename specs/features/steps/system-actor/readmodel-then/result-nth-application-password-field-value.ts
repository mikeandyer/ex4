import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * [事件風暴部位: ReadModel - ListApplicationPasswords]
 * 參考 System-ReadModel-Handler.md
 */
Then(
  '查詢結果中第 {int} 組應用程式密碼的 {word} 應為 {string}',
  async function (this: CustomWorld, index: number, field: string, expected: string) {
    const data = this.queryResult ?? this.lastResult;
    assert.ok(data, '沒有查詢結果');
    const items = Array.isArray(data) ? data : (data as { items?: Record<string, unknown>[] })?.items ?? [];
    assert.ok(Array.isArray(items), '查詢結果不是陣列');
    assert.ok(items.length >= index, `查詢結果只有 ${items.length} 組，無法取得第 ${index} 組`);
    const item = items[index - 1] as Record<string, unknown>;
    const value = item[field];
    const valueStr = value instanceof Date ? value.toISOString() : String(value ?? '');
    const resolvedExpected = this.ids.get(expected) ?? expected;
    assert.strictEqual(valueStr, resolvedExpected, `第 ${index} 組欄位 "${field}"：預期 "${resolvedExpected}"，實際 "${valueStr}"`);
  },
);
