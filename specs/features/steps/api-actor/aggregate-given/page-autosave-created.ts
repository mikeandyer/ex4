import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 已為頁面 {string} 建立自動儲存，標題為 {string}', async function (this: CustomWorld, userName: string, pageId: string, title: string) {
  const authorId = this.ids.get(userName);
  if (!authorId) throw new Error(`找不到用戶 '${userName}' 的 ID`);

  const parentDbId = this.ids.get(pageId);
  if (!parentDbId) throw new Error(`找不到頁面 '${pageId}' 的 ID`);

  await this.prisma.post.create({
    data: {
      authorId,
      parentId: parentDbId,
      title,
      slug: title.toLowerCase().replace(/\s+/g, '-') + '-autosave',
      content: null,
      status: 'INHERIT' as any,
      type: 'REVISION',
      publishedAt: new Date(),
      createdAt: new Date(),
      updatedAt: new Date(),
    },
  });
});
