import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Aggregate-Given-Handler
// 為指定分類建立 term_meta 記錄
Given('分類 {string} 有 meta {string} 為 {string}', async function (this: CustomWorld, catId: string, metaKey: string, metaValue: string) {
  const realId = this.ids.get(catId);
  if (!realId) throw new Error(`找不到分類 '${catId}' 的 ID`);

  await this.prisma.termMeta.create({
    data: {
      termId: realId,
      metaKey,
      metaValue,
    },
  });
});
