import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 筆媒體的標題應為 {string}', async function (this: CustomWorld, nth: number, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const list = Array.isArray(this.queryResult)
    ? (this.queryResult as Record<string, unknown>[])
    : Array.isArray(data['items']) ? (data['items'] as Record<string, unknown>[]) : [];
  assert.ok(list.length >= nth, `媒體數量不足：期望至少 ${nth} 筆，實際 ${list.length} 筆`);
  const media = list[nth - 1];
  const title = media['title'] as Record<string, unknown> | string | undefined;
  const rendered = typeof title === 'object' ? title?.['rendered'] : title;
  assert.strictEqual(String(rendered), expected, `第 ${nth} 筆媒體標題不正確：預期 "${expected}"，實際 "${rendered}"`);
});
