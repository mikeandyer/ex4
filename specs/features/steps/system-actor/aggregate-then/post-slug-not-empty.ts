import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 slug 不為空', async function (this: CustomWorld, postIdRef: string) {
  const postId = this.ids.get(postIdRef) ?? postIdRef;
  const post = await this.prisma.post.findUnique({ where: { id: postId } });
  assert.ok(post, `文章 ${postIdRef} 不存在`);
  assert.ok(post.slug && post.slug.length > 0, `文章 ${postIdRef} 的 slug 應不為空`);
});
