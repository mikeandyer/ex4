import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('頁面的 author 應為用戶 {string} 的 ID', async function (this: CustomWorld, userName: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const id = data.id as string;
  assert.ok(id, '查詢結果沒有 id 欄位');

  let dbUserId = this.ids.get(userName);
  if (!dbUserId) {
    const user = await this.prisma.user.findFirst({ where: { username: userName } });
    if (!user) throw new Error(`找不到用戶 '${userName}' 的 ID`);
    dbUserId = user.id;
    this.ids.set(userName, user.id);
  }

  const page = await this.prisma.post.findUnique({ where: { id } });
  assert.ok(page, `頁面 '${id}' 不存在`);

  assert.strictEqual(page.authorId, dbUserId, `頁面的 author 應為 '${dbUserId}'，實際為 '${page.authorId}'`);
});

Then('頁面 {string} 的 author 應為用戶 {string} 的 ID', async function (this: CustomWorld, pageId: string, userName: string) {
  const dbPageId = this.ids.get(pageId);
  if (!dbPageId) throw new Error(`找不到頁面 '${pageId}' 的 ID`);

  let dbUserId = this.ids.get(userName);
  if (!dbUserId) {
    const user = await this.prisma.user.findFirst({ where: { username: userName } });
    if (!user) throw new Error(`找不到用戶 '${userName}' 的 ID`);
    dbUserId = user.id;
    this.ids.set(userName, user.id);
  }

  const page = await this.prisma.post.findUnique({ where: { id: dbPageId } });
  assert.ok(page, `頁面 '${pageId}' 不存在`);

  assert.strictEqual(page.authorId, dbUserId, `頁面 '${pageId}' 的 author 應為 '${dbUserId}'，實際為 '${page.authorId}'`);
});
