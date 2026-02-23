import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  /^頁面 "([^"]+)" 的 (status|title|parent|featured_media|menu_order|template|content protected) 應為 "([^"]+)"$/,
  async function (this: CustomWorld, pageIdRef: string, fieldName: string, expectedValue: string) {
    const pageId = this.ids.get(pageIdRef) ?? pageIdRef;
    const page = await this.prisma.post.findUnique({ where: { id: pageId } });
    if (!page) throw new Error(`頁面 ${pageIdRef} 不存在`);

    const fieldMap: Record<string, () => string | number | null> = {
      status: () => page.status,
      title: () => page.title,
      parent: () => (page.parentId === null ? '0' : this.ids.get(page.parentId) ?? page.parentId),
      featured_media: () => {
        if (!page.featuredMediaId) return '0';
        for (const [ref, id] of this.ids) {
          if (id === page.featuredMediaId) return ref;
        }
        return page.featuredMediaId;
      },
      menu_order: () => page.menuOrder,
      template: () => page.template,
      'content protected': () => (page.password !== null && page.password !== '' ? 'true' : 'false'),
    };
    const getter = fieldMap[fieldName];
    if (!getter) throw new Error(`未知欄位: ${fieldName}`);
    const actual = String(getter());
    assert.strictEqual(actual, expectedValue, `頁面 ${pageIdRef} 的 ${fieldName} 應為 "${expectedValue}"，實際為 "${actual}"`);
  },
);
