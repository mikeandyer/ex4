import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('佈景主題已註冊以下選單位置：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();
  const locationsMeta: Array<{ name: string; description: string; menu: number }> = rows.map((row) => ({
    name: row['name'],
    description: row['description'] ?? '',
    menu: 0,
  }));
  const navMenuLocations: Record<string, number> = Object.fromEntries(
    locationsMeta.map((loc) => [loc.name, loc.menu]),
  );
  await this.prisma.option.upsert({
    where: { optionName: 'nav_menu_locations' },
    update: { optionValue: JSON.stringify(navMenuLocations) },
    create: { optionName: 'nav_menu_locations', optionValue: JSON.stringify(navMenuLocations) },
  });
  await this.prisma.option.upsert({
    where: { optionName: '_test_menu_locations_meta' },
    update: { optionValue: JSON.stringify(locationsMeta) },
    create: { optionName: '_test_menu_locations_meta', optionValue: JSON.stringify(locationsMeta) },
  });
});
