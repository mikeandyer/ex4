import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('頁面 {string} 的 content raw 應為 {string}', async function (this: CustomWorld, pageId: string, expected: string) {
  const dbPageId = this.ids.get(pageId);
  if (!dbPageId) throw new Error(`找不到頁面 '${pageId}' 的 ID`);

  const page = await this.prisma.post.findUnique({ where: { id: dbPageId } });
  assert.ok(page, `頁面 '${pageId}' 不存在`);

  assert.strictEqual(page.content, expected, `頁面 '${pageId}' 的 content 應為 '${expected}'，實際為 '${page.content}'`);
});
