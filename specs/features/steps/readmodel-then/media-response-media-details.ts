import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('媒體的 media_details 應包含 {string}', async function (this: CustomWorld, key: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const mediaDetails = data['media_details'] as Record<string, unknown> | undefined;
  assert.ok(mediaDetails, '媒體不包含 media_details 欄位');
  assert.ok(
    key in mediaDetails,
    `媒體的 media_details 不包含 "${key}" 欄位，實際 keys 為 ${Object.keys(mediaDetails).join(', ')}`
  );
});
