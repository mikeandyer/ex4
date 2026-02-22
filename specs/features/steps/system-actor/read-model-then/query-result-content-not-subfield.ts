import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

function getNested(obj: unknown, path: string): unknown {
  const parts = path.split('.');
  let cur: unknown = obj;
  for (const p of parts) {
    if (cur == null || typeof cur !== 'object') return undefined;
    cur = (cur as Record<string, unknown>)[p];
  }
  return cur;
}

Then(
  '查詢結果的 {string} 不應包含 {string} 子欄位',
  async function (this: CustomWorld, parentPath: string, subfield: string) {
    const data = this.queryResult ?? this.lastResult;
    assert.ok(data, '沒有查詢結果');
    const parent = getNested(data, parentPath);
    if (parent && typeof parent === 'object') {
      const val = getNested(parent, subfield);
      assert.ok(val === undefined, `"${parentPath}" 不應包含子欄位 "${subfield}"`);
    }
  },
);
