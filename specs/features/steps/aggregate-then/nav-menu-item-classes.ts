import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目 {string} 的 classes 應包含 {string}', async function (this: CustomWorld, itemId: string, expectedClass: string) {
  const dbId = this.ids.get(itemId);
  if (!dbId) throw new Error(`找不到 '${itemId}' 的 ID`);

  const meta = await this.prisma.postMeta.findUnique({
    where: { postId_metaKey: { postId: dbId, metaKey: '_menu_item_classes' } },
  });
  assert.ok(meta, `選單項目 '${itemId}' 沒有 _menu_item_classes meta`);

  const classes: string[] = JSON.parse(meta.metaValue ?? '[]');
  assert.ok(classes.includes(expectedClass), `選單項目 '${itemId}' 的 classes 應包含 '${expectedClass}'，實際為 ${JSON.stringify(classes)}`);
});
