import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已有文章，slug 為 {string}', async function (this: CustomWorld, slug: string) {
  // 需要一個作者，取第一個可用的用戶 ID
  const authorId = this.ids.values().next().value;
  if (!authorId) throw new Error('找不到任何用戶 ID，請先建立用戶');

  await this.prisma.post.create({
    data: {
      authorId,
      title: `Post with slug ${slug}`,
      slug,
      status: 'PUBLISH',
    },
  });
});
