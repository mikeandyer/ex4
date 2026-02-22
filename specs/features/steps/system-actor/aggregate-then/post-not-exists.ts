import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 應不存在於資料庫', async function (this: CustomWorld, postIdRef: string) {
  const postId = this.ids.get(postIdRef) ?? postIdRef;
  const post = await this.prisma.post.findUnique({ where: { id: postId } });
  assert.strictEqual(post, null, `文章 ${postIdRef} 應不存在，但找到了`);
});
