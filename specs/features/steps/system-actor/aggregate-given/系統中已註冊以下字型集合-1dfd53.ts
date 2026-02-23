import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已註冊以下字型集合：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();
  for (const row of rows) {
    const slug = row['slug'] ?? row['name']?.toLowerCase().replace(/\s+/g, '-') ?? 'unknown';
    const collection = {
      slug,
      name: row['name'] ?? slug,
      description: row['description'] ?? '',
      font_families: [],
      categories: [],
    };
    await this.prisma.option.upsert({
      where: { optionName: `font_collection_${slug}` },
      update: { optionValue: JSON.stringify(collection) },
      create: { optionName: `font_collection_${slug}`, optionValue: JSON.stringify(collection) },
    });
  }
});
