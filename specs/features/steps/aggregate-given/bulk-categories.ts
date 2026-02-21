import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Aggregate-Given-Handler
// 批量建立指定數量的分類（用於分頁測試）
Given('系統中有 {int} 個分類', async function (this: CustomWorld, count: number) {
  for (let i = 1; i <= count; i++) {
    await this.prisma.term.create({
      data: {
        name: `Category-${i}`,
        slug: `category-${i}`,
        taxonomy: 'CATEGORY',
        description: null,
        count: 0,
        parentId: null,
      },
    });
  }
});
