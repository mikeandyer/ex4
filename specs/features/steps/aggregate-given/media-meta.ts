import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('媒體 {string} 有 meta {string} 為 {string}', async function (this: CustomWorld, mediaId: string, metaKey: string, metaValue: string) {
  const dbId = this.ids.get(mediaId);
  if (!dbId) throw new Error(`找不到媒體 '${mediaId}' 的 ID，請先建立媒體`);

  await this.prisma.postMeta.upsert({
    where: { postId_metaKey: { postId: dbId, metaKey } },
    update: { metaValue },
    create: { postId: dbId, metaKey, metaValue },
  });
});
