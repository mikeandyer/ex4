import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下選單位置：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  // Build nav_menu_locations registry: { [name]: menuId }
  const navMenuLocations: Record<string, number> = {};
  const locationsMeta: Array<{ name: string; description: string; menu: number }> = [];

  for (const row of rows) {
    const menuId = row['menu'] ? parseInt(row['menu'], 10) || 0 : 0;
    navMenuLocations[row['name']] = menuId;
    locationsMeta.push({
      name: row['name'],
      description: row['description'] ?? '',
      menu: menuId,
    });
  }

  await this.prisma.option.upsert({
    where: { optionName: 'nav_menu_locations' },
    update: { optionValue: JSON.stringify(navMenuLocations) },
    create: { optionName: 'nav_menu_locations', optionValue: JSON.stringify(navMenuLocations) },
  });

  // Store full metadata for test assertions
  await this.prisma.option.upsert({
    where: { optionName: '_test_menu_locations_meta' },
    update: { optionValue: JSON.stringify(locationsMeta) },
    create: { optionName: '_test_menu_locations_meta', optionValue: JSON.stringify(locationsMeta) },
  });

  this.memo.set('menuLocations', locationsMeta);
});
