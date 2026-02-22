import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, postId: string, metaKey: string, metaValue: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const meta = await this.prisma.postMeta.findUnique({
    where: { postId_metaKey: { postId: dbPostId, metaKey } },
  });
  assert.ok(meta, `文章 '${postId}' 不存在 meta key '${metaKey}'`);

  assert.strictEqual(meta.metaValue, metaValue, `文章 '${postId}' 的 meta '${metaKey}' 應為 '${metaValue}'，實際為 '${meta.metaValue}'`);
});
