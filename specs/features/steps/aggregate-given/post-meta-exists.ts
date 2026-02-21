import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('文章 {string} 有 meta {string} 為 {string}', async function (this: CustomWorld, postId: string, metaKey: string, metaValue: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  await this.prisma.postMeta.upsert({
    where: { postId_metaKey: { postId: dbPostId, metaKey } },
    update: { metaValue },
    create: { postId: dbPostId, metaKey, metaValue },
  });
});
