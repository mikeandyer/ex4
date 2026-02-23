import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已註冊字型集合 {string}，name {string}', async function (this: CustomWorld, param1: string, param2: string) {
  const slug = param1;
  const collection = { slug, name: param2, description: '', font_families: [], categories: [] };
  await this.prisma.option.upsert({
    where: { optionName: `font_collection_${slug}` },
    update: { optionValue: JSON.stringify(collection) },
    create: { optionName: `font_collection_${slug}`, optionValue: JSON.stringify(collection) },
  });
});
