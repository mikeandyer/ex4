import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(/^文章的 sticky 應為 (true|false)$/, async function (this: CustomWorld, expected: string) {
  const postId = this.memo.get('lastPostId') as string | undefined;
  if (!postId) throw new Error('無最後建立的文章');

  const post = await this.prisma.post.findUnique({ where: { id: postId } });
  assert.ok(post, '文章不存在');
  const expectedBool = expected === 'true';
  assert.strictEqual(post.sticky, expectedBool, `sticky 預期 ${expected}，實際 ${post.sticky}`);
});
