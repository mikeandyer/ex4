import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有 {int} 則已核准留言屬於文章 {string}', async function (this: CustomWorld, count: number, postAlias: string) {
  const postDbId = this.ids.get(postAlias);
  if (!postDbId) throw new Error(`找不到文章 '${postAlias}' 的 ID`);

  const baseDate = new Date('2026-01-01T00:00:00Z');
  for (let i = 0; i < count; i++) {
    const createdAt = new Date(baseDate.getTime() + i * 86400000);
    await this.prisma.comment.create({
      data: {
        postId: postDbId,
        authorName: `Commenter ${i + 1}`,
        content: `Bulk comment ${i + 1}`,
        status: 'APPROVE',
        type: 'COMMENT',
        createdAt,
        createdAtGmt: createdAt,
      },
    });
  }
});
