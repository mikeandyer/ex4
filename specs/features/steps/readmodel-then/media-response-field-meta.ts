import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('媒體的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, metaKey: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const meta = data['meta'] as Record<string, unknown> | undefined;
  assert.ok(meta, '媒體不包含 meta 欄位');
  assert.strictEqual(String(meta[metaKey]), expected, `媒體的 meta.${metaKey} 不正確：預期 "${expected}"，實際 "${meta[metaKey]}"`);
});
