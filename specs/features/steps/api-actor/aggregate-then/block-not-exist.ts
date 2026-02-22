import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('系統中應不存在區塊 {string}', async function (this: CustomWorld, blockId: string) {
  const dbId = this.ids.get(blockId);
  assert.ok(dbId, `找不到區塊 '${blockId}' 的 ID`);

  const block = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.strictEqual(block, null, `區塊 '${blockId}' 應不存在，但仍存在於資料庫中`);
});
