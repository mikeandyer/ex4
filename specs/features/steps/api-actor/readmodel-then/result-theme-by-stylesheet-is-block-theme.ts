import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('查詢結果中 stylesheet 為 {string} 的佈景主題 is_block_theme 應為 {word}', async function (this: CustomWorld, stylesheet: string, expectedBool: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = this.queryResult as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  const item = items.find(i => i['stylesheet'] === stylesheet);
  assert.ok(item, `找不到 stylesheet 為 '${stylesheet}' 的佈景主題`);
  assert.strictEqual(item['is_block_theme'], expectedBool === 'true', `is_block_theme 不正確`);
});
