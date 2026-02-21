import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('WordPress.org 佈景模式目錄中沒有符合 category {string} 的模式', async function (this: CustomWorld, category: string) {
  this.memo.set('pattern_directory_items', []);
  this.memo.set('pattern_directory_category_filter', category);
  // Store empty array in Option table so the API route returns 0 items for any category (fake adapter).
  await this.prisma.option.upsert({
    where: { optionName: 'pattern_directory_items_data' },
    update: { optionValue: JSON.stringify([]) },
    create: {
      optionName: 'pattern_directory_items_data',
      optionValue: JSON.stringify([]),
      autoload: false,
    },
  });
});
