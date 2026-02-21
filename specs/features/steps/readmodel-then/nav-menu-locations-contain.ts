import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導覽選單的 locations 應包含 {string}', async function (this: CustomWorld, location: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const locations = data.locations as string[];
  assert.ok(Array.isArray(locations), '導覽選單的 locations 應為陣列');
  assert.ok(locations.includes(location), `導覽選單的 locations 應包含 "${location}"，實際為 [${locations.join(', ')}]`);
});
