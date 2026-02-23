import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteNavMenuItemCommand {
  navMenuItemId?: string;
  itemId?: string;
}

export interface ForceDeleteNavMenuItemResult {
  deleted: boolean;
  previous: { id: string; title: string; type?: string };
}

export class ForceDeleteNavMenuItemService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteNavMenuItemCommand): Promise<ForceDeleteNavMenuItemResult> {
    const itemId = command.navMenuItemId ?? command.itemId;
    if (!itemId) throw new Error('menu item not found');

    const item = await this.prisma.post.findFirst({
      where: { id: itemId, type: 'NAV_MENU_ITEM' },
    });
    if (!item) throw new Error('menu item not found');

    await this.prisma.$transaction(async (tx) => {
      await tx.termRelationship.deleteMany({ where: { postId: itemId } });
      await tx.post.updateMany({
        where: { parentId: itemId },
        data: { parentId: null },
      });
      await tx.post.delete({ where: { id: itemId } });
    });

    return {
      deleted: true,
      previous: { id: itemId, title: item.title, type: 'custom' },
    };
  }
}
