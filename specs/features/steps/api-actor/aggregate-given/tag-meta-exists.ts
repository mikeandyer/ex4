import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('標籤 {string} 有 meta {string} 為 {string}', async function (this: CustomWorld, tagId: string, metaKey: string, metaValue: string) {
  const realId = this.ids.get(tagId);
  if (!realId) throw new Error(`找不到標籤 '${tagId}' 的真實 ID`);
  await this.prisma.termMeta.create({
    data: {
      termId: realId,
      metaKey,
      metaValue,
    },
  });
});
