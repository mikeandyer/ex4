import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 系統中有 {int} 個字型集合
 * @description 批次建立指定數量的字型集合（用於分頁測試）
 * @example
 *   Given 系統中有 8 個字型集合
 */
Given('系統中有 {int} 個字型集合', async function (this: CustomWorld, count: number) {
  for (let i = 1; i <= count; i++) {
    const slug = `test-collection-${i}`;
    const data = {
      slug,
      name: `Test Collection ${i}`,
      description: '',
      font_families: [],
      categories: [],
    };
    await this.prisma.option.upsert({
      where: { optionName: `font_collection_${slug}` },
      update: { optionValue: JSON.stringify(data) },
      create: {
        optionName: `font_collection_${slug}`,
        optionValue: JSON.stringify(data),
        autoload: true,
      },
    });
  }
});
