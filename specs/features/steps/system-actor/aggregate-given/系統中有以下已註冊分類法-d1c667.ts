import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下已註冊分類法：', async function (this: CustomWorld, table: DataTable) {
  for (const row of table.hashes()) {
    const typesVal = row['types'];
    const types = typesVal
      ? typesVal.startsWith('[')
        ? JSON.parse(typesVal)
        : [typesVal]
      : [];
    const showInRest = row['show_in_rest'] === 'true' || row['show_in_rest'] === undefined;
    const taxData = {
      name: row['name'],
      slug: row['slug'],
      description: row['description'] ?? '',
      hierarchical: row['hierarchical'] === 'true',
      types,
      show_in_rest: showInRest,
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
