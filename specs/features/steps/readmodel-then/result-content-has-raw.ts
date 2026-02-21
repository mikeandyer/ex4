import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中 content 應包含 raw 欄位', async function (this: CustomWorld) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const content = data.content as Record<string, unknown>;
  assert.ok(content, 'content 欄位不存在');
  assert.ok('raw' in content, 'content 應包含 raw 屬性');
});
