import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導航 {string} 的修訂版本數量應為 {int}', async function (this: CustomWorld, navId: string, expectedCount: number) {
  const dbId = this.ids.get(navId);
  if (!dbId) throw new Error(`找不到 '${navId}' 的 ID`);

  const count = await this.prisma.post.count({
    where: { parentId: dbId, type: 'REVISION' as any },
  });
  assert.strictEqual(count, expectedCount, `導航 '${navId}' 的修訂版本數量應為 ${expectedCount}，實際為 ${count}`);
});
