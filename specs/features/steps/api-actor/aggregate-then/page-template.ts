import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('頁面的 template 應為 {string}', async function (this: CustomWorld, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const id = data.id as string;
  assert.ok(id, '查詢結果沒有 id 欄位');

  const page = await this.prisma.post.findUnique({ where: { id } });
  assert.ok(page, `頁面 '${id}' 不存在`);

  assert.strictEqual(page.template, expected, `template 應為 '${expected}'，實際為 '${page.template}'`);
});

Then('頁面 {string} 的 template 應為 {string}', async function (this: CustomWorld, pageId: string, expected: string) {
  const dbPageId = this.ids.get(pageId);
  if (!dbPageId) throw new Error(`找不到頁面 '${pageId}' 的 ID`);

  const page = await this.prisma.post.findUnique({ where: { id: dbPageId } });
  assert.ok(page, `頁面 '${pageId}' 不存在`);

  assert.strictEqual(page.template, expected, `頁面 '${pageId}' template 應為 '${expected}'，實際為 '${page.template}'`);
});
