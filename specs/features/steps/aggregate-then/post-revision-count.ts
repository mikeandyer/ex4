import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的修訂版本數量應為 {int}', async function (this: CustomWorld, postId: string, expectedCount: number) {
  const dbId = this.ids.get(postId);
  assert.ok(dbId, `找不到文章 '${postId}' 的 ID`);

  const count = await this.prisma.post.count({
    where: { parentId: dbId, type: 'REVISION' as any },
  });
  assert.strictEqual(count, expectedCount, `文章 '${postId}' 的修訂版本數量應為 ${expectedCount}，實際為 ${count}`);
});
