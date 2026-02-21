import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已有區塊，slug 為 {string}', async function (this: CustomWorld, slug: string) {
  const authorId = this.ids.values().next().value;
  if (!authorId) throw new Error('找不到可用的用戶 ID，請先建立用戶');

  await this.prisma.post.create({
    data: {
      authorId,
      title: slug,
      slug,
      content: null,
      status: 'DRAFT' as any,
      type: 'WP_BLOCK' as any,
      createdAt: new Date(),
      updatedAt: new Date(),
    },
  });
});
