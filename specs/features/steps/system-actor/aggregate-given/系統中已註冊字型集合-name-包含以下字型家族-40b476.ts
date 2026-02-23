import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已註冊字型集合 {string}，name {string}，包含以下字型家族：', async function (this: CustomWorld, param1: string, param2: string, table: DataTable) {
  const slug = param1;
  const fontFamilies = table.hashes().map((row) => ({
    name: row['name'],
    fontFamily: row['fontFamily'] ?? row['name'],
    slug: row['slug'] ?? row['name']?.toLowerCase().replace(/\s+/g, '-') ?? 'unknown',
    category: row['category'] ?? '',
  }));
  const existing = await this.prisma.option.findUnique({
    where: { optionName: `font_collection_${slug}` },
  });
  const collection = existing?.optionValue
    ? { ...JSON.parse(existing.optionValue), font_families: fontFamilies }
    : { slug, name: param2, description: '', font_families: fontFamilies, categories: [] };
  await this.prisma.option.upsert({
    where: { optionName: `font_collection_${slug}` },
    update: { optionValue: JSON.stringify(collection) },
    create: { optionName: `font_collection_${slug}`, optionValue: JSON.stringify(collection) },
  });
});
