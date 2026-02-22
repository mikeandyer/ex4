import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('WordPress.org 佈景模式目錄中有以下模式：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();
  this.memo.set('pattern_directory_items', rows);
  // Pattern directory items come from the WordPress.org external API.
  // Store mock data in the Option table so the API route can serve it (fake adapter).
  await this.prisma.option.upsert({
    where: { optionName: 'pattern_directory_items_data' },
    update: { optionValue: JSON.stringify(rows) },
    create: {
      optionName: 'pattern_directory_items_data',
      optionValue: JSON.stringify(rows),
      autoload: false,
    },
  });
});
