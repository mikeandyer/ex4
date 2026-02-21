import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目的 classes 應包含 {string}', async function (this: CustomWorld, expectedClass: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const classes = (data.class_list ?? data.classes) as string[];
  assert.ok(Array.isArray(classes), '選單項目的 classes 應為陣列');
  assert.ok(classes.includes(expectedClass), `選單項目的 classes 應包含 "${expectedClass}"，實際為 [${classes.join(', ')}]`);
});
