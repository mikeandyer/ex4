import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 應仍然存在', async function (this: CustomWorld, blockId: string) {
  const dbId = this.ids.get(blockId);
  assert.ok(dbId, `找不到區塊 '${blockId}' 的 ID`);

  const block = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(block, `區塊 '${blockId}' 應仍然存在，但在資料庫中找不到`);
});
