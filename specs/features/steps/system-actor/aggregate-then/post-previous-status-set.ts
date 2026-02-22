import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 previousStatus 應已設定', async function (this: CustomWorld, postIdRef: string) {
  const postId = this.ids.get(postIdRef) ?? postIdRef;
  const meta = await this.prisma.postMeta.findUnique({
    where: { postId_metaKey: { postId, metaKey: '_wp_trash_meta_status' } },
  });
  assert.ok(meta, `文章 ${postIdRef} 的 previousStatus 應已設定`);
});
