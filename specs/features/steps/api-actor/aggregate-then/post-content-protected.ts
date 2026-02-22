import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(/^文章 "([^"]*)" 的 content 的 protected 應為 (true|false)$/, async function (this: CustomWorld, postId: string, expected: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbPostId } });
  assert.ok(post, `文章 '${postId}' 不存在`);

  const isProtected = post.password != null && post.password !== '';
  const expectedProtected = expected === 'true';
  assert.strictEqual(isProtected, expectedProtected, `文章 '${postId}' 的 content protected 應為 ${expectedProtected}，實際為 ${isProtected}`);
});
