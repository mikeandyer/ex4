import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('頁面的 date 不為空', async function (this: CustomWorld) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const id = data.id as string;
  assert.ok(id, '查詢結果沒有 id 欄位');

  const page = await this.prisma.post.findUnique({ where: { id } });
  assert.ok(page, `頁面 '${id}' 不存在`);

  assert.ok(page.publishedAt, `date 不應為空，但實際為 null`);
});

Then('頁面的 date 應為 {string}', async function (this: CustomWorld, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const id = data.id as string;
  assert.ok(id, '查詢結果沒有 id 欄位');

  const page = await this.prisma.post.findUnique({ where: { id } });
  assert.ok(page, `頁面 '${id}' 不存在`);
  assert.ok(page.publishedAt, `date 為 null`);

  const actual = page.publishedAt.toISOString();
  const normalizeD = (d: string) => (d.includes('Z') || d.includes('+') || /[+-]\d{2}:\d{2}$/.test(d)) ? d : d + 'Z';
  const expectedDate = new Date(normalizeD(expected)).toISOString();
  assert.strictEqual(actual, expectedDate, `date 應為 '${expectedDate}'，實際為 '${actual}'`);
});

Then('頁面 {string} 的 date 不為空', async function (this: CustomWorld, pageId: string) {
  const dbPageId = this.ids.get(pageId);
  if (!dbPageId) throw new Error(`找不到頁面 '${pageId}' 的 ID`);

  const page = await this.prisma.post.findUnique({ where: { id: dbPageId } });
  assert.ok(page, `頁面 '${pageId}' 不存在`);

  assert.ok(page.publishedAt, `頁面 '${pageId}' 的 date 不應為空，但實際為 null`);
});

Then('頁面 {string} 的 modified 應晚於建立時間', async function (this: CustomWorld, pageId: string) {
  const dbPageId = this.ids.get(pageId);
  if (!dbPageId) throw new Error(`找不到頁面 '${pageId}' 的 ID`);

  const page = await this.prisma.post.findUnique({ where: { id: dbPageId } });
  assert.ok(page, `頁面 '${pageId}' 不存在`);

  assert.ok(
    page.updatedAt.getTime() > page.createdAt.getTime(),
    `頁面 '${pageId}' 的 updatedAt (${page.updatedAt.toISOString()}) 應晚於 createdAt (${page.createdAt.toISOString()})`,
  );
});
