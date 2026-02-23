import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('選單位置 {string} 尚未指派任何導覽選單', async function (this: CustomWorld, param1: string) {
  const navOpt = await this.prisma.option.findUnique({ where: { optionName: 'nav_menu_locations' } });
  if (navOpt?.optionValue) {
    const navMenuLocations: Record<string, string | number> = JSON.parse(navOpt.optionValue);
    delete navMenuLocations[param1];
    await this.prisma.option.update({
      where: { optionName: 'nav_menu_locations' },
      data: { optionValue: JSON.stringify(navMenuLocations) },
    });
  }
  const metaOpt = await this.prisma.option.findUnique({ where: { optionName: '_test_menu_locations_meta' } });
  if (metaOpt?.optionValue) {
    const meta: Array<{ name: string; description: string; menu: number | string }> = JSON.parse(metaOpt.optionValue);
    const updated = meta.map((loc) => (loc.name === param1 ? { ...loc, menu: 0 } : loc));
    await this.prisma.option.update({
      where: { optionName: '_test_menu_locations_meta' },
      data: { optionValue: JSON.stringify(updated) },
    });
  }
});
