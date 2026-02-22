import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, blockId: string, metaKey: string, expectedValue: string) {
  const dbId = this.ids.get(blockId);
  assert.ok(dbId, `找不到區塊 '${blockId}' 的 ID`);

  const meta = await this.prisma.postMeta.findFirst({
    where: { postId: dbId, metaKey },
  });
  assert.ok(meta, `區塊 '${blockId}' 沒有 meta key '${metaKey}'`);
  assert.strictEqual(meta.metaValue, expectedValue, `區塊 '${blockId}' 的 meta '${metaKey}' 應為 '${expectedValue}'，實際為 '${meta.metaValue}'`);
});
