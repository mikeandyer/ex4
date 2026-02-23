import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

function menuRefToUuid(ref: string): string {
  const match = ref.match(/(\d+)$/);
  if (match) {
    const num = parseInt(match[1], 10);
    return `00000000-0000-0000-0007-${String(num).padStart(12, '0')}`;
  }
  return ref;
}

Given('選單位置 {string} 已指派導覽選單 {string}', async function (this: CustomWorld, param1: string, param2: string) {
  let menuId = this.ids.get(param2);
  if (!menuId) {
    const explicitId = menuRefToUuid(param2);
    const term = await this.prisma.term.upsert({
      where: { id: explicitId },
      update: {},
      create: { id: explicitId, name: param2, slug: param2.toLowerCase(), taxonomy: 'NAV_MENU' },
    });
    menuId = term.id;
    this.ids.set(param2, menuId);
  }
  const navOpt = await this.prisma.option.findUnique({ where: { optionName: 'nav_menu_locations' } });
  const navMenuLocations: Record<string, string | number> = navOpt?.optionValue
    ? JSON.parse(navOpt.optionValue)
    : {};
  navMenuLocations[param1] = menuId;
  await this.prisma.option.upsert({
    where: { optionName: 'nav_menu_locations' },
    update: { optionValue: JSON.stringify(navMenuLocations) },
    create: { optionName: 'nav_menu_locations', optionValue: JSON.stringify(navMenuLocations) },
  });
  const metaOpt = await this.prisma.option.findUnique({ where: { optionName: '_test_menu_locations_meta' } });
  if (metaOpt?.optionValue) {
    const meta: Array<{ name: string; description: string; menu: number | string }> = JSON.parse(metaOpt.optionValue);
    const updated = meta.map((loc) => (loc.name === param1 ? { ...loc, menu: menuId } : loc));
    await this.prisma.option.update({
      where: { optionName: '_test_menu_locations_meta' },
      data: { optionValue: JSON.stringify(updated) },
    });
  }
});
