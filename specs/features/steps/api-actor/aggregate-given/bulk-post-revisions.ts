import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('文章 {string} 有 {int} 筆修訂版本', async function (this: CustomWorld, postId: string, count: number) {
  const parentDbId = this.ids.get(postId);
  if (!parentDbId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const parentPost = await this.prisma.post.findUnique({ where: { id: parentDbId } });
  if (!parentPost) throw new Error(`文章 '${postId}' 不存在`);

  const baseDate = new Date('2026-01-01T00:00:00Z');

  for (let i = 0; i < count; i++) {
    const date = new Date(baseDate.getTime() + i * 86400000);
    await this.prisma.post.create({
      data: {
        authorId: parentPost.authorId,
        parentId: parentDbId,
        title: `Revision ${i + 1}`,
        slug: `post-revision-${i + 1}`,
        content: null,
        status: 'INHERIT' as any,
        type: 'REVISION' as any,
        publishedAt: date,
        createdAt: date,
        updatedAt: date,
      },
    });
  }
});
