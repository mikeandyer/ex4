import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 系統中有以下字型集合：
 * @description 在系統中註冊字型集合（Font Collection 為唯讀資源，透過 Prisma 寫入種子資料模擬已註冊狀態）
 * @example
 *   Given 系統中有以下字型集合：
 *     | slug         | name         | description             |
 *     | google-fonts | Google Fonts | Google Fonts collection |
 */
Given('系統中有以下字型集合：', async function (this: CustomWorld, dataTable: DataTable) {
  const rows = dataTable.hashes();
  for (const row of rows) {
    const collectionData = {
      slug: row['slug'],
      name: row['name'],
      description: row['description'] ?? '',
      font_families: [],
      categories: [],
    };
    await this.prisma.option.upsert({
      where: { optionName: `font_collection_${row['slug']}` },
      update: { optionValue: JSON.stringify(collectionData) },
      create: {
        optionName: `font_collection_${row['slug']}`,
        optionValue: JSON.stringify(collectionData),
        autoload: true,
      },
    });
    this.ids.set(row['slug'], row['slug']);
  }
});
