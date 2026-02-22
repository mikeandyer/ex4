import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 系統中有以下字型家族：
 * @description 在資料庫中建立字型家族（FontFamily）記錄。
 *   DataTable 欄位: id, name, slug, fontFamily, preview, theme_json_version
 * @example
 *   Given 系統中有以下字型家族：
 *     | id     | name      | slug      | fontFamily              |
 *     | FF-001 | Open Sans | open-sans | 'Open Sans', sans-serif |
 */
Given('系統中有以下字型家族：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();
  for (const row of rows) {
    const slug = row['slug'] ?? row['name'].toLowerCase().replace(/\s+/g, '-');
    const ff = await this.prisma.fontFamily.upsert({
      where: { slug },
      update: {},
      create: {
        name: row['name'],
        slug,
        fontFamily: row['font_family'] ?? row['fontFamily'] ?? row['name'],
        preview: row['preview'] ?? null,
        themeJsonVersion: row['theme_json_version'] ? Number(row['theme_json_version']) : 3,
      },
    });
    if (row['id']) this.ids.set(row['id'], ff.id);
    this.ids.set(row['name'], ff.id);
    this.ids.set(slug, ff.id);
  }
});
