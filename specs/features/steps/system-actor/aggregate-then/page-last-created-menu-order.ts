import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('頁面的 menu_order 應為 {int}', async function (this: CustomWorld, expected: number) {
  const pageId = this.memo.get('lastPageId') as string | undefined;
  if (!pageId) throw new Error('沒有最後建立的頁面');
  const page = await this.prisma.post.findUnique({ where: { id: pageId } });
  if (!page) throw new Error(`頁面 ${pageId} 不存在`);
  assert.strictEqual(page.menuOrder, expected, `menu_order 應為 ${expected}，實際為 ${page.menuOrder}`);
});
