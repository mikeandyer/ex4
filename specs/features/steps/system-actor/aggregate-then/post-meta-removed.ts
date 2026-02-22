import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 meta 應已移除', async function (this: CustomWorld, postIdRef: string) {
  const postId = this.ids.get(postIdRef) ?? postIdRef;
  const metas = await this.prisma.postMeta.findMany({ where: { postId } });
  assert.strictEqual(metas.length, 0, `文章 ${postIdRef} 的 meta 應已移除，但仍有 ${metas.length} 筆`);
});
