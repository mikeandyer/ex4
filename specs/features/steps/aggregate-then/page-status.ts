import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  'DRAFT': 'DRAFT',
  'PENDING': 'PENDING',
  'PUBLISH': 'PUBLISH',
  'PRIVATE': 'PRIVATE',
  'FUTURE': 'FUTURE',
  'TRASH': 'TRASH',
};

Then('頁面的狀態應為 {string}', async function (this: CustomWorld, expectedStatus: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const id = data.id as string;
  assert.ok(id, '查詢結果沒有 id 欄位');

  const page = await this.prisma.post.findUnique({ where: { id } });
  assert.ok(page, `頁面 '${id}' 不存在`);

  const expected = statusMap[expectedStatus] ?? expectedStatus;
  assert.strictEqual(page.status, expected, `頁面的狀態應為 '${expected}'，實際為 '${page.status}'`);
});

Then('頁面 {string} 的狀態應為 {string}', async function (this: CustomWorld, pageId: string, expectedStatus: string) {
  const dbPageId = this.ids.get(pageId);
  if (!dbPageId) throw new Error(`找不到頁面 '${pageId}' 的 ID`);

  const page = await this.prisma.post.findUnique({ where: { id: dbPageId } });
  assert.ok(page, `頁面 '${pageId}' 不存在`);

  const expected = statusMap[expectedStatus] ?? expectedStatus;
  assert.strictEqual(page.status, expected, `頁面 '${pageId}' 的狀態應為 '${expected}'，實際為 '${page.status}'`);
});
