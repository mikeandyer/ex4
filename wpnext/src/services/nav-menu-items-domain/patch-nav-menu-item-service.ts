import { PrismaClient } from '@generated/prisma';

export interface PatchNavMenuItemCommand {
  navMenuItemId: string;
  title?: string;
  url?: string;
  parent?: string | null;
  status?: string;
  target?: string;
  menu_order?: number;
  classes?: string[];
}

export interface PatchNavMenuItemResult {
  id: string;
}

export class PatchNavMenuItemService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: PatchNavMenuItemCommand): Promise<PatchNavMenuItemResult> {
    const id = cmd.navMenuItemId;
    const item = await this.prisma.post.findUnique({
      where: { id, type: 'NAV_MENU_ITEM' as any },
    });
    if (!item) {
      throw new Error('menu item not found');
    }

    try {
    const data: Record<string, unknown> = {};
    if (cmd.title != null) data.title = cmd.title;
    if (cmd.url != null) data.content = cmd.url;
    if (cmd.parent != null) data.parentId = cmd.parent === '0' || cmd.parent === '' ? null : cmd.parent;
    if (cmd.menu_order != null) data.menuOrder = cmd.menu_order;

    if (cmd.status === 'trash' || cmd.status === 'TRASH') {
      data.status = 'TRASH' as any;
    }

    if (Object.keys(data).length > 0) {
      await this.prisma.post.update({
        where: { id },
        data: data as any,
      });
    }

    if (cmd.classes && cmd.classes.length > 0) {
      await this.prisma.postMeta.upsert({
        where: { postId_metaKey: { postId: id, metaKey: '_menu_item_classes' } },
        create: { postId: id, metaKey: '_menu_item_classes', metaValue: JSON.stringify(cmd.classes) },
        update: { metaValue: JSON.stringify(cmd.classes) },
      });
    }

    if (cmd.target != null) {
      await this.prisma.postMeta.upsert({
        where: { postId_metaKey: { postId: id, metaKey: '_menu_item_target' } },
        create: { postId: id, metaKey: '_menu_item_target', metaValue: cmd.target },
        update: { metaValue: cmd.target },
      });
    }
    } catch (e) {
      if (e && typeof e === 'object' && 'code' in e && (e as { code: string }).code === 'P2025') {
        throw new Error('menu item not found');
      }
      throw e;
    }

    return { id };
  }
}
