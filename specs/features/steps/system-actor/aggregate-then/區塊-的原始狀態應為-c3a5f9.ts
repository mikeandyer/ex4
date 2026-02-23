import assert from 'node:assert/strict';
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Then('區塊 {string} 的原始狀態應為 {string}', async function (this: CustomWorld, param1: string, param2: string) {
  const blockId = this.ids.get(param1) ?? param1;
  const meta = await this.prisma.postMeta.findUnique({
    where: { postId_metaKey: { postId: blockId, metaKey: '_wp_trash_meta_status' } },
  });
  assert.ok(meta, `區塊 ${param1} 的原始狀態應已記錄`);
  assert.strictEqual(meta.metaValue?.toLowerCase(), param2.toLowerCase(), `區塊 ${param1} 的原始狀態應為 ${param2}`);
});
