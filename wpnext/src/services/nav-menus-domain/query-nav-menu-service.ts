import { PrismaClient } from '@generated/prisma';

export interface QueryNavMenuCommand {
  navMenuId?: string;
}

export class QueryNavMenuService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryNavMenuCommand): Promise<unknown> {
    const navMenuId = cmd.navMenuId ?? cmd['導覽選單'] ?? cmd['menuRef'];
    if (!navMenuId) throw new Error('nav menu not found');
    const menu = await this.prisma.term.findFirst({
      where: { id: navMenuId, taxonomy: 'NAV_MENU' },
    });
    if (!menu) throw new Error('nav menu not found');
    return {
      id: menu.id,
      name: menu.name,
      slug: menu.slug,
      description: menu.description,
    };
  }
}
