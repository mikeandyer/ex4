import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 的 date 不為空', async function (this: CustomWorld, blockId: string) {
  const dbId = this.ids.get(blockId);
  assert.ok(dbId, `找不到區塊 '${blockId}' 的 ID`);

  const block = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(block, `區塊 '${blockId}' 不存在`);

  assert.ok(block.publishedAt != null, `區塊 '${blockId}' 的 date 不應為空`);
});
