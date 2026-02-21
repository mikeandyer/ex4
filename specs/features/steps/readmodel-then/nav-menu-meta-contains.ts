import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導覽選單的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, metaKey: string, expectedValue: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const meta = data.meta as Record<string, unknown>;
  assert.ok(meta !== null && typeof meta === 'object', '導覽選單的 meta 應為物件');
  assert.strictEqual(String(meta[metaKey]), expectedValue, `導覽選單的 meta["${metaKey}"] 不正確：預期 "${expectedValue}"，實際 "${meta[metaKey]}"`);
});
