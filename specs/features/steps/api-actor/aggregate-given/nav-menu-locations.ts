import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given(/^導覽選單 "(.+)" 的 locations 為 (\[.+\])$/, async function (this: CustomWorld, menuId: string, locationsJson: string) {
  const dbTermId = this.ids.get(menuId);
  if (!dbTermId) throw new Error(`找不到導覽選單 '${menuId}' 的 ID`);

  await this.prisma.termMeta.upsert({
    where: { termId_metaKey: { termId: dbTermId, metaKey: 'menu_locations' } },
    update: { metaValue: locationsJson },
    create: { termId: dbTermId, metaKey: 'menu_locations', metaValue: locationsJson },
  });
});
