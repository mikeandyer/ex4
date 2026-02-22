import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 modified 應已更新', async function (this: CustomWorld, postIdRef: string) {
  const postId = this.ids.get(postIdRef) ?? postIdRef;
  const post = await this.prisma.post.findUnique({ where: { id: postId } });
  assert.ok(post, `文章 ${postIdRef} 不存在`);
  assert.ok(post.updatedAt > post.createdAt, `文章 ${postIdRef} 的 modified 應已更新`);
});
