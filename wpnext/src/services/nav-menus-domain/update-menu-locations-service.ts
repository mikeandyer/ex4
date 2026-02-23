import { PrismaClient } from '@generated/prisma';

export interface UpdateMenuLocationsCommand {
  menu_id: string;
  locations?: string[];
}

export class UpdateMenuLocationsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: UpdateMenuLocationsCommand): Promise<void> {
    const menuId = command.menu_id;
    const locations = command.locations;

    const term = await this.prisma.term.findFirst({
      where: { id: menuId, taxonomy: 'NAV_MENU' },
    });
    if (!term) {
      throw new Error('nav menu not found');
    }

    if (locations === undefined) {
      return;
    }

    const metaOpt = await this.prisma.option.findUnique({
      where: { optionName: '_test_menu_locations_meta' },
    });
    const registeredSlugs = new Set<string>();
    if (metaOpt?.optionValue) {
      try {
        const meta: Array<{ name: string }> = JSON.parse(metaOpt.optionValue);
        for (const loc of meta) {
          registeredSlugs.add(loc.name);
        }
      } catch {
        // ignore
      }
    }

    for (const loc of locations) {
      if (!registeredSlugs.has(loc)) {
        throw new Error('invalid location slug');
      }
    }

    await this.prisma.termMeta.upsert({
      where: { termId_metaKey: { termId: menuId, metaKey: 'menu_locations' } },
      update: { metaValue: JSON.stringify(locations) },
      create: {
        id: crypto.randomUUID(),
        termId: menuId,
        metaKey: 'menu_locations',
        metaValue: JSON.stringify(locations),
      },
    });

    const navMenuOpt = await this.prisma.option.findUnique({
      where: { optionName: 'nav_menu_locations' },
    });
    let navMenuLocations: Record<string, string> = {};
    if (navMenuOpt?.optionValue) {
      try {
        navMenuLocations = JSON.parse(navMenuOpt.optionValue);
      } catch {
        // ignore
      }
    }
    for (const [loc, mid] of Object.entries(navMenuLocations)) {
      if (mid === menuId) {
        delete navMenuLocations[loc];
      }
    }
    for (const loc of locations) {
      navMenuLocations[loc] = menuId;
    }
    await this.prisma.option.upsert({
      where: { optionName: 'nav_menu_locations' },
      update: { optionValue: JSON.stringify(navMenuLocations) },
      create: { optionName: 'nav_menu_locations', optionValue: JSON.stringify(navMenuLocations) },
    });
  }
}
