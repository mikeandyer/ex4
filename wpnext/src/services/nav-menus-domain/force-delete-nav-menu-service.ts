import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteNavMenuCommand {
  menuId?: string;
}

export interface ForceDeleteNavMenuResult {
  deleted: boolean;
  previous: Record<string, unknown>;
}

export class ForceDeleteNavMenuService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteNavMenuCommand): Promise<ForceDeleteNavMenuResult> {
    const menuId = command.menuId;
    if (!menuId) throw new Error('nav menu not found');

    const menu = await this.prisma.term.findFirst({
      where: { id: menuId, taxonomy: 'NAV_MENU' },
    });
    if (!menu) throw new Error('nav menu not found');

    const previous = { id: menu.id, name: menu.name, slug: menu.slug };

    await this.prisma.$transaction(async (tx) => {
      const opt = await tx.option.findUnique({ where: { optionName: 'nav_menu_locations' } });
      if (opt?.optionValue) {
        try {
          const locations = JSON.parse(opt.optionValue) as Record<string, string>;
          let changed = false;
          for (const [loc, mid] of Object.entries(locations)) {
            if (mid === menuId) {
              locations[loc] = '0';
              changed = true;
            }
          }
          if (changed) {
            await tx.option.update({
              where: { optionName: 'nav_menu_locations' },
              data: { optionValue: JSON.stringify(locations) },
            });
          }
        } catch {
          // ignore parse errors
        }
      }
      await tx.term.delete({ where: { id: menuId } });
    });

    return { deleted: true, previous };
  }
}
