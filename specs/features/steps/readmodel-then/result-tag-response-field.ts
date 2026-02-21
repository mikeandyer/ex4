import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Helper: get tag response data from queryResult or lastResponse
async function getTagData(world: CustomWorld): Promise<Record<string, unknown>> {
  if (world.queryResult) return world.queryResult as Record<string, unknown>;
  assert.ok(world.lastResponse, '沒有 HTTP 回應');
  const data = await world.lastResponse.clone().json();
  world.queryResult = data;
  return data as Record<string, unknown>;
}

Then('標籤的名稱應為 {string}', async function (this: CustomWorld, expected: string) {
  const data = await getTagData(this);
  assert.strictEqual(data['name'], expected, `name 不正確：預期 "${expected}"，實際 "${data['name']}"`);
});

Then('標籤的 slug 應為 {string}', async function (this: CustomWorld, expected: string) {
  const data = await getTagData(this);
  assert.strictEqual(data['slug'], expected, `slug 不正確：預期 "${expected}"，實際 "${data['slug']}"`);
});

Then('標籤的 slug 不為空', async function (this: CustomWorld) {
  const data = await getTagData(this);
  assert.ok(data['slug'], `slug 應不為空，實際為 "${data['slug']}"`);
});

Then('標籤的 description 應為 {string}', async function (this: CustomWorld, expected: string) {
  const data = await getTagData(this);
  assert.strictEqual(data['description'], expected, `description 不正確：預期 "${expected}"，實際 "${data['description']}"`);
});

Then('標籤的 taxonomy 應為 {string}', async function (this: CustomWorld, expected: string) {
  const data = await getTagData(this);
  assert.strictEqual(data['taxonomy'], expected, `taxonomy 不正確：預期 "${expected}"，實際 "${data['taxonomy']}"`);
});

Then('標籤的 count 應為 {int}', async function (this: CustomWorld, expected: number) {
  const data = await getTagData(this);
  assert.strictEqual(data['count'], expected, `count 不正確：預期 ${expected}，實際 ${data['count']}`);
});

Then('標籤的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, metaKey: string, expected: string) {
  const data = await getTagData(this);
  const meta = data['meta'] as Record<string, unknown>;
  assert.ok(meta, '回應中沒有 meta 欄位');
  assert.strictEqual(String(meta[metaKey]), expected, `meta.${metaKey} 不正確：預期 "${expected}"，實際 "${meta[metaKey]}"`);
});
