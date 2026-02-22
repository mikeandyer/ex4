import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('文章 {string} 關聯分類 {string}', async function (this: CustomWorld, postId: string, categoryId: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const dbTermId = this.ids.get(categoryId);
  if (!dbTermId) throw new Error(`找不到分類 '${categoryId}' 的 ID`);

  await this.prisma.termRelationship.create({
    data: { postId: dbPostId, termId: dbTermId },
  });
});
