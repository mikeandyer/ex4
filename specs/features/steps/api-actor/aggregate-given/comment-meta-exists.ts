import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('留言 {string} 有 meta {string} 為 {string}', async function (this: CustomWorld, commentAlias: string, metaKey: string, metaValue: string) {
  const commentDbId = this.ids.get(commentAlias);
  if (!commentDbId) throw new Error(`找不到留言 '${commentAlias}' 的 ID`);

  await this.prisma.commentMeta.create({
    data: {
      commentId: commentDbId,
      metaKey,
      metaValue,
    },
  });
});
