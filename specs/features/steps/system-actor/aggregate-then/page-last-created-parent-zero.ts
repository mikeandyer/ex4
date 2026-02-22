import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('頁面的 parent 應為 0', async function (this: CustomWorld) {
  const pageId = this.memo.get('lastPageId') as string | undefined;
  if (!pageId) throw new Error('沒有最後建立的頁面');
  const page = await this.prisma.post.findUnique({ where: { id: pageId } });
  if (!page) throw new Error(`頁面 ${pageId} 不存在`);
  assert.strictEqual(page.parentId, null, `parent 應為 null（0），實際為 '${page.parentId}'`);
});
