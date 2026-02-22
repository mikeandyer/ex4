import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('可見狀態集合不應包含 {string}', async function (this: CustomWorld, status: string) {
  const data = this.queryResult ?? this.lastResult;
  assert.ok(data, '沒有查詢結果');
  const result = data as { visibleStatuses?: string[] };
  const statuses = result.visibleStatuses ?? [];
  assert.ok(!statuses.includes(status), `可見狀態集合不應包含 "${status}"，實際 ${JSON.stringify(statuses)}`);
});
