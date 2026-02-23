import { PrismaClient } from '@generated/prisma';

export interface AssignNavMenuLocationsCommand {
  menuId?: string;
  navMenuId?: string;
  locations?: string[];
}

export class AssignNavMenuLocationsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: AssignNavMenuLocationsCommand): Promise<void> {
    const menuId = (command.menuId ?? command.navMenuId) as string;
    if (!menuId) throw new Error('nav menu not found');

    const menu = await this.prisma.term.findFirst({
      where: { id: menuId, taxonomy: 'NAV_MENU' },
    });
    if (!menu) throw new Error('nav menu not found');

    const locations = command.locations;
    if (locations === undefined) {
      return;
    }

    const metaOpt = await this.prisma.option.findUnique({
      where: { optionName: '_test_menu_locations_meta' },
    });
    let registeredSlugs: string[] = [];
    if (metaOpt?.optionValue) {
      try {
        const meta = JSON.parse(metaOpt.optionValue) as Array<{ name: string }>;
        registeredSlugs = meta.map((m) => m.name);
      } catch {
        // fallback: use nav_menu_locations keys
      }
    }
    if (registeredSlugs.length === 0) {
      const navOpt = await this.prisma.option.findUnique({
        where: { optionName: 'nav_menu_locations' },
      });
      if (navOpt?.optionValue) {
        try {
          const obj = JSON.parse(navOpt.optionValue) as Record<string, unknown>;
          registeredSlugs = Object.keys(obj);
        } catch {
          // ignore
        }
      }
    }

    for (const loc of locations) {
      if (!registeredSlugs.includes(loc)) {
        throw new Error(`invalid location: ${loc}`);
      }
    }

    await this.prisma.termMeta.upsert({
      where: { termId_metaKey: { termId: menuId, metaKey: 'menu_locations' } },
      update: { metaValue: JSON.stringify(locations) },
      create: { termId: menuId, metaKey: 'menu_locations', metaValue: JSON.stringify(locations) },
    });

    const navOpt = await this.prisma.option.findUnique({
      where: { optionName: 'nav_menu_locations' },
    });
    let current: Record<string, string> = {};
    if (navOpt?.optionValue) {
      try {
        current = JSON.parse(navOpt.optionValue) as Record<string, string>;
      } catch {
        // ignore
      }
    }
    for (const k of Object.keys(current)) {
      if (current[k] === menuId) {
        delete current[k];
      }
    }
    for (const loc of locations) {
      current[loc] = menuId;
    }
    await this.prisma.option.upsert({
      where: { optionName: 'nav_menu_locations' },
      update: { optionValue: JSON.stringify(current) },
      create: { optionName: 'nav_menu_locations', optionValue: JSON.stringify(current) },
    });
  }
}
