import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  '文章的 content 的 protected 應為 true',
  async function (this: CustomWorld) {
    const postId = this.memo.get('lastPostId') as string | undefined;
    if (!postId) throw new Error('無最後建立的文章');

    const post = await this.prisma.post.findUnique({ where: { id: postId } });
    assert.ok(post, '文章不存在');
    assert.ok(post.password && post.password.length > 0, 'content protected 應為 true（有密碼）');
  },
);
