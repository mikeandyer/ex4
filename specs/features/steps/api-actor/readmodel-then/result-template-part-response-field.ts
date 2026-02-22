import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Helper: get template-part response data from queryResult or lastResponse
async function getPartData(world: CustomWorld): Promise<Record<string, unknown>> {
  if (world.queryResult) return world.queryResult as Record<string, unknown>;
  assert.ok(world.lastResponse, '沒有 HTTP 回應');
  const data = await world.lastResponse.clone().json();
  world.queryResult = data;
  return data as Record<string, unknown>;
}

Then('模板組件的 area 應為 {string}', async function (this: CustomWorld, expected: string) {
  const data = await getPartData(this);
  assert.strictEqual(data['area'], expected, `area 不正確：預期 "${expected}"，實際 "${data['area']}"`);
});

Then('模板組件的 type 應為 {string}', async function (this: CustomWorld, expected: string) {
  const data = await getPartData(this);
  assert.strictEqual(data['type'], expected, `type 不正確：預期 "${expected}"，實際 "${data['type']}"`);
});

Then('模板組件的狀態應為 {string}', async function (this: CustomWorld, expected: string) {
  const data = await getPartData(this);
  assert.strictEqual(String(data['status']).toUpperCase(), expected.toUpperCase(), `status 不正確：預期 "${expected}"，實際 "${data['status']}"`);
});

Then('模板組件的 title rendered 應為 {string}', async function (this: CustomWorld, expected: string) {
  const data = await getPartData(this);
  const title = data['title'] as Record<string, unknown> | undefined;
  assert.ok(title, 'title 欄位不存在');
  assert.strictEqual(title['rendered'], expected, `title.rendered 不正確：預期 "${expected}"，實際 "${title['rendered']}"`);
});

Then('模板組件的 content raw 應為 {string}', async function (this: CustomWorld, expected: string) {
  const data = await getPartData(this);
  const content = data['content'] as Record<string, unknown> | undefined;
  assert.ok(content, 'content 欄位不存在');
  assert.strictEqual(content['raw'], expected, `content.raw 不正確：預期 "${expected}"，實際 "${content['raw']}"`);
});

Then('模板組件的 content raw 應為空', async function (this: CustomWorld) {
  const data = await getPartData(this);
  const content = data['content'] as Record<string, unknown> | undefined;
  const raw = content?.['raw'] ?? data['content'];
  assert.ok(!raw || raw === '', `content.raw 應為空，實際為 "${raw}"`);
});

Then('模板組件的 modified 應晚於建立時間', async function (this: CustomWorld) {
  const data = await getPartData(this);
  const modified = data['modified'] as string | undefined;
  const date = data['date'] as string | undefined;
  assert.ok(modified, 'modified 欄位不存在');
  assert.ok(date, 'date 欄位不存在');
  assert.ok(
    new Date(modified) >= new Date(date),
    `modified (${modified}) 應晚於或等於 date (${date})`,
  );
});

Then('模板組件的 author 應為用戶 {string} 的 ID', async function (this: CustomWorld, userName: string) {
  const data = await getPartData(this);
  const userId = this.memo.get(`${userName}_id`) as string | undefined;
  assert.ok(userId, `找不到用戶 '${userName}' 的 ID，請先認證`);
  assert.strictEqual(String(data['author']), String(userId), `author 不正確：預期 ${userId}，實際 ${data['author']}`);
});
