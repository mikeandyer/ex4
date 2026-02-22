import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('頁面 {string} 的修訂版本數量應為 {int}', async function (this: CustomWorld, pageId: string, expectedCount: number) {
  const dbId = this.ids.get(pageId);
  assert.ok(dbId, `找不到頁面 '${pageId}' 的 ID`);

  const count = await this.prisma.post.count({
    where: { parentId: dbId, type: 'REVISION' as any },
  });
  assert.strictEqual(count, expectedCount, `頁面 '${pageId}' 的修訂版本數量應為 ${expectedCount}，實際為 ${count}`);
});
