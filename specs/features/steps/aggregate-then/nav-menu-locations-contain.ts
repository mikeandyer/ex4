import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(/導覽選單 "(.+)" 的 locations 為 (\[.+\])/, async function (this: CustomWorld, menuId: string, locationsJson: string) {
  const dbId = this.ids.get(menuId);
  if (!dbId) throw new Error(`找不到 '${menuId}' 的 ID`);

  const expectedLocations = JSON.parse(locationsJson) as string[];

  const meta = await this.prisma.termMeta.findUnique({
    where: { termId_metaKey: { termId: dbId, metaKey: 'menu_locations' } },
  });
  assert.ok(meta, `導覽選單 '${menuId}' 沒有 menu_locations meta`);

  const storedLocations: string[] = JSON.parse(meta.metaValue ?? '[]');
  for (const loc of expectedLocations) {
    assert.ok(storedLocations.includes(loc), `導覽選單 '${menuId}' 的 locations 應包含 '${loc}'，實際為 ${JSON.stringify(storedLocations)}`);
  }
});

Then('導覽選單 {string} 的 locations 應包含 {string}', async function (this: CustomWorld, menuId: string, location: string) {
  const dbId = this.ids.get(menuId);
  if (!dbId) throw new Error(`找不到 '${menuId}' 的 ID`);

  const meta = await this.prisma.termMeta.findUnique({
    where: { termId_metaKey: { termId: dbId, metaKey: 'menu_locations' } },
  });
  assert.ok(meta, `導覽選單 '${menuId}' 沒有 menu_locations meta`);

  const storedLocations: string[] = JSON.parse(meta.metaValue ?? '[]');
  assert.ok(storedLocations.includes(location), `導覽選單 '${menuId}' 的 locations 應包含 '${location}'，實際為 ${JSON.stringify(storedLocations)}`);
});
