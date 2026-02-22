import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('頁面 {string} 有 {int} 筆修訂版本', async function (this: CustomWorld, pageId: string, count: number) {
  const parentDbId = this.ids.get(pageId);
  if (!parentDbId) throw new Error(`找不到頁面 '${pageId}' 的 ID`);

  const parentPage = await this.prisma.post.findUnique({ where: { id: parentDbId } });
  if (!parentPage) throw new Error(`頁面 '${pageId}' 不存在`);

  const baseDate = new Date('2026-01-01T00:00:00Z');

  for (let i = 0; i < count; i++) {
    const date = new Date(baseDate.getTime() + i * 86400000);
    await this.prisma.post.create({
      data: {
        authorId: parentPage.authorId,
        parentId: parentDbId,
        title: `Revision ${i + 1}`,
        slug: `page-revision-${i + 1}`,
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
