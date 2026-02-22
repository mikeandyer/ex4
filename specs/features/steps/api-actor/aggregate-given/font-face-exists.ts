import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step Given 字型家族 {string} 有以下字型面：
 * @description 使用 DataTable 在資料庫中建立字型面記錄，關聯到指定字型家族
 * @example
 *   Given 字型家族 "FF-001" 有以下字型面：
 *     | id     | fontFamily | fontStyle | fontWeight |
 *     | FC-001 | Open Sans  | normal    | 400        |
 */
Given('字型家族 {string} 有以下字型面：', async function (this: CustomWorld, fontFamilyAlias: string, table: DataTable) {
  const familyId = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const rows = table.hashes();
  for (const row of rows) {
    const ff = await this.prisma.fontFace.create({
      data: {
        fontFamilyId: familyId,
        fontFamilyCss: row['font_family_css'] ?? row['font_family'] ?? row['fontFamily'] ?? fontFamilyAlias,
        src: row['src'] ?? '',
        fontStyle: row['font_style'] ?? row['fontStyle'] ?? null,
        fontWeight: row['font_weight'] ?? row['fontWeight'] ?? null,
        fontDisplay: row['font_display'] ?? row['fontDisplay'] ?? null,
        fontStretch: row['font_stretch'] ?? row['fontStretch'] ?? null,
        unicodeRange: row['unicode_range'] ?? row['unicodeRange'] ?? null,
        preview: row['preview'] ?? null,
      },
    });
    if (row['id']) this.ids.set(row['id'], ff.id);
  }
});
