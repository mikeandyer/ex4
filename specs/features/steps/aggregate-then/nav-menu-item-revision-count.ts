import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目 {string} 的修訂版本數量應為 {int}', async function (this: CustomWorld, itemId: string, expectedCount: number) {
  const dbId = this.ids.get(itemId);
  if (!dbId) throw new Error(`找不到 '${itemId}' 的 ID`);

  const count = await this.prisma.post.count({
    where: { parentId: dbId, type: 'REVISION' as any },
  });
  assert.strictEqual(count, expectedCount, `選單項目 '${itemId}' 的修訂版本數量應為 ${expectedCount}，實際為 ${count}`);
});
