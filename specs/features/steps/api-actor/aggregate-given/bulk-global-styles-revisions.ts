import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('全域樣式 {string} 有 {int} 筆修訂版本', async function (this: CustomWorld, gsId: string, count: number) {
  const parentDbId = this.ids.get(gsId);
  if (!parentDbId) throw new Error(`找不到全域樣式 '${gsId}' 的 ID`);

  const authorId = this.ids.values().next().value as string | undefined;
  if (!authorId) throw new Error('找不到任何用戶 ID，請先建立用戶');

  const baseDate = new Date();
  for (let i = 0; i < count; i++) {
    const revDate = new Date(baseDate.getTime() + i * 86400000);
    await this.prisma.post.create({
      data: {
        authorId,
        parentId: parentDbId,
        title: `Global Styles Revision ${i + 1}`,
        slug: `global-styles-revision-${gsId}-${i + 1}`,
        status: 'INHERIT' as any,
        type: 'REVISION' as any,
        publishedAt: revDate,
        createdAt: revDate,
        updatedAt: revDate,
      },
    });
  }
});
