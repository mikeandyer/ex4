import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  /^頁面的 content protected 應為 (true|false)$/,
  async function (this: CustomWorld, expected: string) {
    const pageId = this.memo.get('lastPageId') as string | undefined;
    if (!pageId) throw new Error('沒有最後建立的頁面');
    const page = await this.prisma.post.findUnique({ where: { id: pageId } });
    if (!page) throw new Error(`頁面 ${pageId} 不存在`);
    const isProtected = page.password !== null && page.password !== '';
    const expectedBool = expected === 'true';
    assert.strictEqual(isProtected, expectedBool, `content.protected 應為 ${expectedBool}，實際密碼為 '${page.password}'`);
  },
);
