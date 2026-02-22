import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  /^頁面的 (type|status|comment_status|ping_status|parent|menu_order|template|author|date) 應為 "([^"]+)"$/,
  async function (this: CustomWorld, fieldName: string, expectedValue: string) {
    const pageId = this.memo.get('lastPageId') as string | undefined;
    if (!pageId) throw new Error('沒有最後建立的頁面');
    const page = await this.prisma.post.findUnique({ where: { id: pageId } });
    if (!page) throw new Error(`頁面 ${pageId} 不存在`);

    const fieldMap: Record<string, () => string | number | null> = {
      type: () => page.type,
      status: () => page.status,
      comment_status: () => page.commentStatus,
      ping_status: () => page.pingStatus,
      parent: () => (page.parentId === null ? '0' : this.ids.get(page.parentId) ?? page.parentId),
      menu_order: () => page.menuOrder,
      template: () => page.template,
      author: () => this.ids.get(page.authorId) ?? page.authorId,
      date: () => (page.publishedAt ? page.publishedAt.toISOString().slice(0, 19) : ''),
    };
    const getter = fieldMap[fieldName];
    if (!getter) throw new Error(`未知欄位: ${fieldName}`);
    const actual = String(getter());
    assert.strictEqual(actual, expectedValue, `頁面的 ${fieldName} 應為 "${expectedValue}"，實際為 "${actual}"`);
  },
);
