import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下分類法：', async function (this: CustomWorld, table: DataTable) {
  for (const row of table.hashes()) {
    this.memo.set(`taxonomy_${row['slug']}`, row);
    const taxData = {
      name: row['name'],
      slug: row['slug'],
      description: row['description'] ?? '',
      hierarchical: row['hierarchical'] === 'true',
      types: row['types'] ? JSON.parse(row['types']) : [],
      rest_base: row['rest_base'] ?? row['slug'],
      rest_namespace: row['rest_namespace'] ?? 'wp/v2',
    };
    await this.prisma.option.upsert({
      where: { optionName: `registered_taxonomy_${row['slug']}` },
      update: { optionValue: JSON.stringify(taxData) },
      create: {
        optionName: `registered_taxonomy_${row['slug']}`,
        optionValue: JSON.stringify(taxData),
      },
    });
  }
});
