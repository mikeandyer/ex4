import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已有媒體，slug 為 {string}', async function (this: CustomWorld, slug: string) {
  const authorId = this.ids.values().next().value as string | undefined;
  if (!authorId) throw new Error('找不到任何用戶 ID，請先建立用戶');

  await this.prisma.post.create({
    data: {
      authorId,
      title: `Media with slug ${slug}`,
      slug,
      status: 'INHERIT' as any,
      type: 'ATTACHMENT' as any,
    },
  });
});
