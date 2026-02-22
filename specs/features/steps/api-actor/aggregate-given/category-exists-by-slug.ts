import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Aggregate-Given-Handler
// 建立一個指定 slug 的分類（用於 slug 重複測試）
Given('系統中已有分類，slug 為 {string}', async function (this: CustomWorld, slug: string) {
  await this.prisma.term.create({
    data: {
      name: slug,
      slug,
      taxonomy: 'CATEGORY',
      description: null,
      count: 0,
      parentId: null,
    },
  });
});
