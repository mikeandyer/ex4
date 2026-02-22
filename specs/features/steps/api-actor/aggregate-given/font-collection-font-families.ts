import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 字型集合 {string} 包含以下字型家族：
 * @description 為指定 slug 的字型集合設定字型家族（font_families）資料
 * @example
 *   And 字型集合 "google-fonts" 包含以下字型家族：
 *     | name      | fontFamily              | slug      | category   |
 *     | Open Sans | 'Open Sans', sans-serif | open-sans | sans-serif |
 */
Given('字型集合 {string} 包含以下字型家族：', async function (this: CustomWorld, collectionSlug: string, dataTable: DataTable) {
  const rows = dataTable.hashes();
  const fontFamilies = [];
  for (const row of rows) {
    const slug = row['slug'] ?? row['name'].toLowerCase().replace(/\s+/g, '-');
    const ff = await this.prisma.fontFamily.upsert({
      where: { slug },
      update: {},
      create: {
        name: row['name'],
        slug,
        fontFamily: row['fontFamily'] ?? row['font_family'] ?? row['name'],
        preview: row['preview'] ?? null,
      },
    });
    fontFamilies.push({
      id: ff.id,
      name: ff.name,
      slug: ff.slug,
      fontFamily: ff.fontFamily,
      category: row['category'] ?? null,
    });
    this.ids.set(row['name'], ff.id);
  }
  const existing = await this.prisma.option.findUnique({
    where: { optionName: `font_collection_${collectionSlug}` },
  });
  if (existing) {
    const data = JSON.parse(existing.optionValue ?? '{}');
    data.font_families = fontFamilies;
    await this.prisma.option.update({
      where: { optionName: `font_collection_${collectionSlug}` },
      data: { optionValue: JSON.stringify(data) },
    });
  }
});
