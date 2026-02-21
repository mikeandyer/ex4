import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('文章 {string} 關聯標籤 {string}', async function (this: CustomWorld, postId: string, tagId: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const dbTermId = this.ids.get(tagId);
  if (!dbTermId) throw new Error(`找不到標籤 '${tagId}' 的 ID`);

  await this.prisma.termRelationship.create({
    data: { postId: dbPostId, termId: dbTermId },
  });
});
