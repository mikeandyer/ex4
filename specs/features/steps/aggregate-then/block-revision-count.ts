import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 的修訂版本數量應為 {int}', async function (this: CustomWorld, blockId: string, expectedCount: number) {
  const dbId = this.ids.get(blockId);
  assert.ok(dbId, `找不到區塊 '${blockId}' 的 ID`);

  const count = await this.prisma.post.count({
    where: { parentId: dbId, type: 'REVISION' as any },
  });
  assert.strictEqual(count, expectedCount, `區塊 '${blockId}' 的修訂版本數量應為 ${expectedCount}，實際為 ${count}`);
});
