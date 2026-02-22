import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  '文章的 author 應為用戶 {string} 的 ID',
  async function (this: CustomWorld, userName: string) {
    const postId = this.memo.get('lastPostId') as string | undefined;
    if (!postId) throw new Error('無最後建立的文章');

    const expectedAuthorId = this.ids.get(userName) ?? userName;
    const post = await this.prisma.post.findUnique({ where: { id: postId } });
    assert.ok(post, `文章 ${postId} 不存在`);
    assert.strictEqual(post.authorId, expectedAuthorId, `author 預期 ${expectedAuthorId}，實際 ${post.authorId}`);
  },
);
