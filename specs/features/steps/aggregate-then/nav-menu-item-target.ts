import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目 {string} 的 target 應為 {string}', async function (this: CustomWorld, itemId: string, expectedTarget: string) {
  const dbId = this.ids.get(itemId);
  if (!dbId) throw new Error(`找不到 '${itemId}' 的 ID`);

  const meta = await this.prisma.postMeta.findUnique({
    where: { postId_metaKey: { postId: dbId, metaKey: '_menu_item_target' } },
  });
  assert.ok(meta, `選單項目 '${itemId}' 沒有 _menu_item_target meta`);

  assert.strictEqual(meta.metaValue, expectedTarget, `選單項目 '${itemId}' 的 target 應為 '${expectedTarget}'，實際為 '${meta.metaValue}'`);
});
