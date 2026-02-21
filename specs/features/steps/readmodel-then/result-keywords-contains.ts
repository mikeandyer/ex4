import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果的 keywords 應包含 {string}', async function (this: CustomWorld, keyword: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.ok(data.keywords, '查詢結果不包含 keywords 欄位');
  const keywords = data.keywords as string[];
  assert.ok(Array.isArray(keywords), 'keywords 不是陣列');
  assert.ok(keywords.includes(keyword), `keywords 不包含 "${keyword}"，目前有: ${keywords.join(', ')}`);
});
