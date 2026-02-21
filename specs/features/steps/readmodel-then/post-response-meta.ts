import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, metaKey: string, metaValue: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const meta = data.meta as Record<string, unknown>;
  assert.ok(meta, 'meta 欄位不存在');
  assert.strictEqual(String(meta[metaKey]), metaValue, `meta["${metaKey}"] 不正確：預期 ${metaValue}，實際 ${meta[metaKey]}`);
});
