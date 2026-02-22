import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中第 {int} 筆修訂版本的 {word} 不為空', async function (this: CustomWorld, nth: number, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const revisions = (data.revisions ?? data) as unknown[];
  const list = Array.isArray(revisions) ? revisions : Array.isArray(data) ? data as unknown[] : [];
  assert.ok(list.length >= nth, `修訂版本數量不足：期望至少 ${nth} 筆，實際 ${list.length} 筆`);
  const revision = list[nth - 1] as Record<string, unknown>;
  const value = revision[field];
  assert.ok(
    value !== null && value !== undefined && value !== '',
    `第 ${nth} 筆修訂版本的 "${field}" 不應為空，實際值為 ${JSON.stringify(value)}`
  );
});
