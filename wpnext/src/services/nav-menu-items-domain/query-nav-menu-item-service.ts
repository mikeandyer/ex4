import { PrismaClient } from '@generated/prisma';

export interface QueryNavMenuItemCommand {
  navMenuItemId?: string;
}

export class QueryNavMenuItemService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryNavMenuItemCommand): Promise<unknown> {
    const navMenuItemId = cmd.navMenuItemId ?? cmd['選單項目'] ?? cmd['itemRef'];
    if (!navMenuItemId) throw new Error('nav menu item not found');
    const item = await this.prisma.post.findFirst({
      where: { id: navMenuItemId, type: 'NAV_MENU_ITEM' },
      include: { author: true },
    });
    if (!item) throw new Error('nav menu item not found');
    return {
      id: item.id,
      title: item.title,
      slug: item.slug,
      content: item.content,
      url: item.content,
      authorId: item.authorId,
    };
  }
}
