import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  /^頁面 "([^"]+)" 的 (parent|featured_media|menu_order) 應為 (\d+)$/,
  async function (this: CustomWorld, pageIdRef: string, fieldName: string, expectedValue: number) {
    const pageId = this.ids.get(pageIdRef) ?? pageIdRef;
    const page = await this.prisma.post.findUnique({ where: { id: pageId } });
    if (!page) throw new Error(`頁面 ${pageIdRef} 不存在`);

    if (fieldName === 'parent') {
      if (expectedValue === 0) {
        assert.strictEqual(page.parentId, null, `parent 應為 null（0），實際為 '${page.parentId}'`);
      } else {
        assert.strictEqual(Number(page.parentId), expectedValue, `parent 應為 ${expectedValue}，實際為 '${page.parentId}'`);
      }
    } else if (fieldName === 'featured_media') {
      assert.strictEqual(Number(page.featuredMediaId ?? 0), expectedValue, `featured_media 應為 ${expectedValue}`);
    } else if (fieldName === 'menu_order') {
      assert.strictEqual(page.menuOrder, expectedValue, `menu_order 應為 ${expectedValue}，實際為 ${page.menuOrder}`);
    } else {
      throw new Error(`未知欄位: ${fieldName}`);
    }
  },
);
