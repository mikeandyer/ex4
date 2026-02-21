import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中第 {int} 筆媒體的 {word} 應包含 raw 欄位', async function (this: CustomWorld, nth: number, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const list = Array.isArray(this.queryResult)
    ? (this.queryResult as Record<string, unknown>[])
    : Array.isArray(data['items']) ? (data['items'] as Record<string, unknown>[]) : [];
  assert.ok(list.length >= nth, `媒體數量不足：期望至少 ${nth} 筆，實際 ${list.length} 筆`);
  const media = list[nth - 1];
  const fieldValue = media[field] as Record<string, unknown> | undefined;
  assert.ok(fieldValue, `第 ${nth} 筆媒體不包含 "${field}" 欄位`);
  assert.ok(
    typeof fieldValue === 'object' && 'raw' in fieldValue,
    `第 ${nth} 筆媒體的 "${field}" 不包含 raw 欄位，實際值為 ${JSON.stringify(fieldValue)}`
  );
});
