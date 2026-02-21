import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 的 title rendered 應為 {string}', async function (this: CustomWorld, blockId: string, expectedTitle: string) {
  const dbId = this.ids.get(blockId);
  assert.ok(dbId, `找不到區塊 '${blockId}' 的 ID`);

  const block = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(block, `區塊 '${blockId}' 不存在`);

  assert.strictEqual(block.title, expectedTitle, `區塊 '${blockId}' 的 title 應為 '${expectedTitle}'，實際為 '${block.title}'`);
});
