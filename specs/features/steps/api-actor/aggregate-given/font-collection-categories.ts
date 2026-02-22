import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 字型集合 {string} 包含以下分類：
 * @description 為指定 slug 的字型集合設定分類（categories）資料
 * @example
 *   And 字型集合 "google-fonts" 包含以下分類：
 *     | slug       | name       |
 *     | sans-serif | Sans Serif |
 *     | serif      | Serif      |
 */
Given('字型集合 {string} 包含以下分類：', async function (this: CustomWorld, collectionSlug: string, dataTable: DataTable) {
  const rows = dataTable.hashes();
  const categories = rows.map(function (row) {
    return {
      slug: row['slug'],
      name: row['name'],
    };
  });
  const existing = await this.prisma.option.findUnique({
    where: { optionName: `font_collection_${collectionSlug}` },
  });
  if (existing) {
    const data = JSON.parse(existing.optionValue ?? '{}');
    data.categories = categories;
    await this.prisma.option.update({
      where: { optionName: `font_collection_${collectionSlug}` },
      data: { optionValue: JSON.stringify(data) },
    });
  }
});
