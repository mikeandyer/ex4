import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 date 應為 {string}', async function (this: CustomWorld, postId: string, expected: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbPostId } });
  assert.ok(post, `文章 '${postId}' 不存在`);
  assert.ok(post.publishedAt, `文章 '${postId}' 的 publishedAt 為 null`);

  const actual = post.publishedAt.toISOString();
  // If the expected string has no timezone suffix, treat it as UTC (append 'Z')
  const normalizedExpected = /[Zz]$|[+-]\d{2}:\d{2}$/.test(expected) ? expected : `${expected}Z`;
  const expectedDate = new Date(normalizedExpected).toISOString();
  assert.strictEqual(actual, expectedDate, `文章 '${postId}' 的 date 應為 '${expectedDate}'，實際為 '${actual}'`);
});
