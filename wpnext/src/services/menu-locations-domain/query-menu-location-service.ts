import { PrismaClient } from '@generated/prisma';

export interface QueryMenuLocationCommand {
  location_name?: string;
}

export interface MenuLocationResult {
  name: string;
  description: string;
  menu: number | string;
}

export class QueryMenuLocationService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryMenuLocationCommand): Promise<MenuLocationResult> {
    const locationName = cmd.location_name;
    if (!locationName || locationName === '') throw new Error('menu location not found');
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
        throw new Error('menu location not found');
      }
    }
    const meta: Array<{ name: string; description: string; menu: number | string }> = metaOpt?.optionValue
      ? (() => {
          try {
            return JSON.parse(metaOpt.optionValue!);
          } catch {
            return [];
          }
        })()
      : [];
    const found = meta.find((l) => l.name === locationName);
    if (found) {
      return {
        name: found.name,
        description: found.description,
        menu: navMenuLocations[locationName] ?? found.menu ?? 0,
      };
    }
    if (locationName in navMenuLocations) {
      return {
        name: locationName,
        description: '',
        menu: navMenuLocations[locationName] ?? 0,
      };
    }
    throw new Error('menu location not found');
  }
}
