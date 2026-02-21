import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * @step 字型家族 {string} 有 {int} 個字型面
 * @description 在指定字型家族下批量建立 N 個字型面（FontFace）記錄。
 *   每個字型面使用自動產生的屬性（fontFamily, src, fontStyle, fontWeight）。
 * @example
 *   Given 字型家族 "FF-001" 有 12 個字型面
 */
Given('字型家族 {string} 有 {int} 個字型面', async function (this: CustomWorld, fontFamilyAlias: string, count: number) {
  const familyId = this.ids.get(fontFamilyAlias) ?? fontFamilyAlias;
  const family = await this.prisma.fontFamily.findUnique({ where: { id: familyId } });
  if (!family) throw new Error(`找不到字型家族 '${fontFamilyAlias}'`);
  for (let i = 1; i <= count; i++) {
    await this.prisma.fontFace.create({
      data: {
        fontFamilyId: family.id,
        fontFamilyCss: family.name,
        src: `https://example.com/font-${i}.woff2`,
        fontStyle: 'normal',
        fontWeight: String(300 + i * 100),
      },
    });
  }
});
