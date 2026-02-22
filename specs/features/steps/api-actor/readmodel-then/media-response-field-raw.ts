import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('媒體的 {word} 的 raw 應為 {string}', async function (this: CustomWorld, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const fieldObj = data[field] as Record<string, unknown> | undefined;
  assert.ok(fieldObj, `媒體不包含 "${field}" 欄位`);
  assert.ok(typeof fieldObj === 'object', `媒體的 "${field}" 不是物件，實際值為 ${JSON.stringify(fieldObj)}`);
  assert.strictEqual(String(fieldObj['raw']), expected, `媒體的 "${field}.raw" 不正確：預期 "${expected}"，實際 "${fieldObj['raw']}"`);
});
