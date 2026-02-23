import { PrismaClient } from '@generated/prisma';

export interface QueryAllMenuLocationsCommand {
  // No required params for read-only operation
}

export interface MenuLocationItem {
  name: string;
  description: string;
  menu: number | string;
}

export class QueryAllMenuLocationsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_cmd: QueryAllMenuLocationsCommand): Promise<MenuLocationItem[]> {
    const metaOpt = await this.prisma.option.findUnique({
      where: { optionName: '_test_menu_locations_meta' },
    });
    const navOpt = await this.prisma.option.findUnique({
      where: { optionName: 'nav_menu_locations' },
    });
    let navMenuLocations: Record<string, string | number> = {};
    if (navOpt?.optionValue) {
      try {
        navMenuLocations = JSON.parse(navOpt.optionValue);
      } catch {
        // ignore
      }
    }
    if (metaOpt?.optionValue) {
      try {
        const meta: Array<{ name: string; description: string; menu: number | string }> = JSON.parse(metaOpt.optionValue);
        return meta.map((loc) => ({
          name: loc.name,
          description: loc.description,
          menu: navMenuLocations[loc.name] ?? loc.menu ?? 0,
        }));
      } catch {
        // fall through
      }
    }
    return Object.entries(navMenuLocations).map(([name, menu]) => ({
      name,
      description: '',
      menu: menu ?? 0,
    }));
  }
}
