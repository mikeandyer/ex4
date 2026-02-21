import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('WordPress.org 佈景模式目錄中沒有符合 keyword {string} 的模式', async function (this: CustomWorld, keyword: string) {
  this.memo.set('pattern_directory_items', []);
  this.memo.set('pattern_directory_keyword_filter', keyword);
  // Store empty array in Option table so the API route returns 0 items for any keyword (fake adapter).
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
