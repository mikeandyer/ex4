import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已註冊字型集合 {string}，name {string}，包含以下分類：', async function (this: CustomWorld, param1: string, param2: string, table: DataTable) {
  const slug = param1;
  const categories = table.hashes().map((row) => ({
    slug: row['slug'],
    name: row['name'] ?? row['slug'],
  }));
  const existing = await this.prisma.option.findUnique({
    where: { optionName: `font_collection_${slug}` },
  });
  const collection = existing?.optionValue
    ? { ...JSON.parse(existing.optionValue), categories }
    : { slug, name: param2, description: '', font_families: [], categories };
  await this.prisma.option.upsert({
    where: { optionName: `font_collection_${slug}` },
    update: { optionValue: JSON.stringify(collection) },
    create: { optionName: `font_collection_${slug}`, optionValue: JSON.stringify(collection) },
  });
});
