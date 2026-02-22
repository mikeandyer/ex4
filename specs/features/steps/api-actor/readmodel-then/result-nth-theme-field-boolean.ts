import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then(/^第 (\d+) 個佈景主題應包含欄位 "([^"]+)" 為 (true|false)$/, async function (this: CustomWorld, nth: number, fieldName: string, expectedBool: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = this.queryResult as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  const item = items[nth - 1];
  assert.ok(item, `第 ${nth} 個佈景主題不存在`);
  assert.strictEqual(item[fieldName], expectedBool === 'true', `欄位 '${fieldName}' 不正確`);
});
