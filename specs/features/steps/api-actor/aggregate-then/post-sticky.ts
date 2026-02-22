import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(/^文章 "([^"]*)" 的 sticky 應為 (true|false)$/, async function (this: CustomWorld, postId: string, expected: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbPostId } });
  assert.ok(post, `文章 '${postId}' 不存在`);

  const expectedSticky = expected === 'true';
  assert.strictEqual(post.sticky, expectedSticky, `文章 '${postId}' 的 sticky 應為 ${expectedSticky}，實際為 ${post.sticky}`);
});
