import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果的 {word} 應包含 rendered 欄位', async function (this: CustomWorld, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const fieldValue = data[field] as Record<string, unknown> | undefined;
  assert.ok(fieldValue, `查詢結果不包含 "${field}" 欄位`);
  assert.ok(
    typeof fieldValue === 'object' && 'rendered' in fieldValue,
    `查詢結果的 "${field}" 不包含 rendered 欄位，實際值為 ${JSON.stringify(fieldValue)}`
  );
});
