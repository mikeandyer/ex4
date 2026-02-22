import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  /^分頁結果的 (per_page|page|orderby|order) 應為 (.+)$/,
  async function (this: CustomWorld, field: string, expected: string) {
    const data = this.queryResult ?? this.lastResult;
    assert.ok(data, '沒有查詢結果');
    const result = data as Record<string, unknown>;
    const actual = result[field];
    const expectedVal = field === 'per_page' || field === 'page' ? parseInt(expected, 10) : expected;
    assert.strictEqual(actual, expectedVal, `分頁結果的 ${field} 預期 ${expected}，實際 ${actual}`);
  },
);
