import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中第 {int} 個選單位置應包含欄位 {string} 為 {string}', async function (this: CustomWorld, nth: number, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const list = Array.isArray(this.queryResult) ? this.queryResult as Record<string, unknown>[] : [];
  assert.ok(list.length >= nth, `選單位置數量不足：期望至少 ${nth} 個，實際 ${list.length} 個`);
  const location = list[nth - 1];
  assert.strictEqual(String(location[field]), expected, `第 ${nth} 個選單位置的 "${field}" 不正確：預期 "${expected}"，實際 "${location[field]}"`);
});
