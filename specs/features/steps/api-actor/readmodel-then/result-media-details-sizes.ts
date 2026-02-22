import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果的 media_details 的 sizes 應包含 {string}', async function (this: CustomWorld, sizeName: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const mediaDetails = data['media_details'] as Record<string, unknown> | undefined;
  assert.ok(mediaDetails, '查詢結果不包含 media_details 欄位');
  const sizes = mediaDetails['sizes'] as Record<string, unknown> | undefined;
  assert.ok(sizes, 'media_details 不包含 sizes 欄位');
  assert.ok(
    sizeName in sizes,
    `media_details.sizes 不包含 "${sizeName}" 尺寸，實際 sizes 為 ${Object.keys(sizes).join(', ')}`
  );
});
