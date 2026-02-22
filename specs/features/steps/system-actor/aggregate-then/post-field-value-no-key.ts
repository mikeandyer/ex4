import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  '文章的 {word} 應為 {string}',
  async function (this: CustomWorld, field: string, expected: string) {
    const postId = this.memo.get('lastPostId') as string | undefined;
    if (!postId) throw new Error('無最後建立的文章，請先執行 InsertPostRecord');

    const post = await this.prisma.post.findUnique({ where: { id: postId } });
    assert.ok(post, `文章 ${postId} 不存在`);

    const fieldMap: Record<string, string> = {
      type: post.type,
      status: post.status,
      comment_status: post.commentStatus,
      ping_status: post.pingStatus,
      format: post.format,
      sticky: String(post.sticky),
    };
    const actual = fieldMap[field] ?? (post as Record<string, unknown>)[field];
    assert.strictEqual(String(actual), expected, `文章 ${field} 預期 "${expected}"，實際 "${actual}"`);
  },
);
