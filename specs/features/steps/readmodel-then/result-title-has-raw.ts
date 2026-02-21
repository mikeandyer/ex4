import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中 title 應包含 raw 欄位', async function (this: CustomWorld) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const title = data.title as Record<string, unknown>;
  assert.ok(title, 'title 欄位不存在');
  assert.ok('raw' in title, 'title 應包含 raw 屬性');
});
