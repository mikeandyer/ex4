import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('頁面 {string} 有 meta {string} 為 {string}', async function (this: CustomWorld, pageId: string, metaKey: string, metaValue: string) {
  const dbPageId = this.ids.get(pageId);
  if (!dbPageId) throw new Error(`找不到頁面 '${pageId}' 的 ID`);

  await this.prisma.postMeta.upsert({
    where: { postId_metaKey: { postId: dbPageId, metaKey } },
    update: { metaValue },
    create: { postId: dbPageId, metaKey, metaValue },
  });
});
