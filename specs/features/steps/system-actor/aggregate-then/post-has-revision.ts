import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 應有一筆修訂版', async function (this: CustomWorld, postIdRef: string) {
  const postId = this.ids.get(postIdRef) ?? postIdRef;
  const revisions = await this.prisma.post.findMany({
    where: { parentId: postId, type: 'REVISION' },
  });
  assert.ok(revisions.length >= 1, `文章 ${postIdRef} 應有一筆修訂版，實際 ${revisions.length} 筆`);
});
