import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('區塊 {string} 有 meta {string} 為 {string}', async function (this: CustomWorld, blockId: string, metaKey: string, metaValue: string) {
  const dbBlockId = this.ids.get(blockId);
  if (!dbBlockId) throw new Error(`找不到區塊 '${blockId}' 的 ID`);

  await this.prisma.postMeta.create({
    data: {
      postId: dbBlockId,
      metaKey,
      metaValue,
    },
  });
});
