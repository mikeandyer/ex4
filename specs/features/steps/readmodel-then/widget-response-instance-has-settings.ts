import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('小工具的 instance 應包含設定資訊', async function (this: CustomWorld) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const instance = data.instance;
  assert.ok(
    instance !== null && instance !== undefined && typeof instance === 'object',
    '小工具的 instance 應包含設定資訊'
  );
});
