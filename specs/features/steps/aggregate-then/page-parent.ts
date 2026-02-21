import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('頁面的 parent 應為 {string}', async function (this: CustomWorld, parentId: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const id = data.id as string;
  assert.ok(id, '查詢結果沒有 id 欄位');

  const dbParentId = this.ids.get(parentId) ?? null;
  assert.ok(dbParentId, `找不到父頁面 '${parentId}' 的 ID`);

  const page = await this.prisma.post.findUnique({ where: { id } });
  assert.ok(page, `頁面 '${id}' 不存在`);

  assert.strictEqual(page.parentId, dbParentId, `parent 應為 '${dbParentId}'，實際為 '${page.parentId}'`);
});

Then('頁面的 parent 應為 {int}', async function (this: CustomWorld, parentVal: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const id = data.id as string;
  assert.ok(id, '查詢結果沒有 id 欄位');

  const page = await this.prisma.post.findUnique({ where: { id } });
  assert.ok(page, `頁面 '${id}' 不存在`);

  if (parentVal === 0) {
    assert.strictEqual(page.parentId, null, `parent 應為 null（0），實際為 '${page.parentId}'`);
  } else {
    assert.strictEqual(Number(page.parentId), parentVal, `parent 應為 ${parentVal}，實際為 '${page.parentId}'`);
  }
});

Then('頁面 {string} 的 parent 應為 {string}', async function (this: CustomWorld, pageId: string, parentId: string) {
  const dbPageId = this.ids.get(pageId);
  if (!dbPageId) throw new Error(`找不到頁面 '${pageId}' 的 ID`);

  const dbParentId = this.ids.get(parentId) ?? null;
  assert.ok(dbParentId, `找不到父頁面 '${parentId}' 的 ID`);

  const page = await this.prisma.post.findUnique({ where: { id: dbPageId } });
  assert.ok(page, `頁面 '${pageId}' 不存在`);

  assert.strictEqual(page.parentId, dbParentId, `頁面 '${pageId}' parent 應為 '${dbParentId}'，實際為 '${page.parentId}'`);
});

Then('頁面 {string} 的 parent 應為 {int}', async function (this: CustomWorld, pageId: string, parentVal: number) {
  const dbPageId = this.ids.get(pageId);
  if (!dbPageId) throw new Error(`找不到頁面 '${pageId}' 的 ID`);

  const page = await this.prisma.post.findUnique({ where: { id: dbPageId } });
  assert.ok(page, `頁面 '${pageId}' 不存在`);

  if (parentVal === 0) {
    assert.strictEqual(page.parentId, null, `頁面 '${pageId}' parent 應為 null（0），實際為 '${page.parentId}'`);
  } else {
    assert.strictEqual(Number(page.parentId), parentVal, `頁面 '${pageId}' parent 應為 ${parentVal}，實際為 '${page.parentId}'`);
  }
});
