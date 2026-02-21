import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('WordPress.org 佈景模式目錄中無任何模式', async function (this: CustomWorld) {
  this.memo.set('pattern_directory_items', []);
  // Store empty array in Option table so the API route returns 0 items (fake adapter).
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
