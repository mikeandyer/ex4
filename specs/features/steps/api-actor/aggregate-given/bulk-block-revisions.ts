import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('區塊 {string} 有 {int} 筆修訂版本', async function (this: CustomWorld, blockId: string, count: number) {
  const parentDbId = this.ids.get(blockId);
  if (!parentDbId) throw new Error(`找不到區塊 '${blockId}' 的 ID`);

  // 使用父區塊的作者
  const parentBlock = await this.prisma.post.findUnique({ where: { id: parentDbId } });
  if (!parentBlock) throw new Error(`區塊 '${blockId}' 不存在`);

  const baseDate = new Date('2026-01-01T00:00:00Z');

  for (let i = 0; i < count; i++) {
    const date = new Date(baseDate.getTime() + i * 86400000);
    await this.prisma.post.create({
      data: {
        authorId: parentBlock.authorId,
        parentId: parentDbId,
        title: `Revision ${i + 1}`,
        slug: `revision-${i + 1}`,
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
