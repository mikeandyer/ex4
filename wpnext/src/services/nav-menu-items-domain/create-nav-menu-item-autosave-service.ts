import { PrismaClient } from '@generated/prisma';

export interface CreateNavMenuItemAutosaveCommand {
  navMenuItemId?: string;
  requesterId?: string;
  title?: string;
  url?: string;
}

export interface CreateNavMenuItemAutosaveResult {
  id: string;
  parentId: string;
  title: string;
  author: string;
}

export class CreateNavMenuItemAutosaveService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: CreateNavMenuItemAutosaveCommand): Promise<CreateNavMenuItemAutosaveResult> {
    const navMenuItemId = command.navMenuItemId as string;
    const requesterId = command.requesterId as string;
    if (!navMenuItemId) throw new Error('menu item not found');
    if (!requesterId) throw new Error('requester required');

    const parent = await this.prisma.post.findFirst({
      where: { id: navMenuItemId, type: 'NAV_MENU_ITEM' },
      include: { meta: true },
    });
    if (!parent) throw new Error('menu item not found');

    const hasContent =
      (command.title != null && String(command.title).trim() !== '') ||
      (command.url != null);
    if (!hasContent) throw new Error('at least one of title, url is required');

    const now = new Date();
    const title = command.title != null ? String(command.title) : parent.title;

    const existingAutosave = await this.prisma.post.findFirst({
      where: {
        parentId: navMenuItemId,
        authorId: requesterId,
        type: 'REVISION',
        meta: { some: { metaKey: 'is_autosave', metaValue: 'true' } },
      },
    });

    let autosave;

    if (existingAutosave) {
      autosave = await this.prisma.post.update({
        where: { id: existingAutosave.id },
        data: {
          title,
          updatedAt: now,
          updatedAtGmt: now,
        },
      });
      if (command.url != null) {
        await this.prisma.postMeta.upsert({
          where: { postId_metaKey: { postId: autosave.id, metaKey: '_menu_item_url' } },
          update: { metaValue: String(command.url) },
          create: { postId: autosave.id, metaKey: '_menu_item_url', metaValue: String(command.url) },
        });
      }
    } else {
      autosave = await this.prisma.post.create({
        data: {
          authorId: requesterId,
          title,
          slug: `nav-menu-item-${parent.id}-autosave-v1`,
          status: 'INHERIT',
          type: 'REVISION',
          parentId: navMenuItemId,
          createdAt: now,
          createdAtGmt: now,
        },
      });
      await this.prisma.postMeta.create({
        data: {
          postId: autosave.id,
          metaKey: 'is_autosave',
          metaValue: 'true',
        },
      });
      if (command.url != null) {
        await this.prisma.postMeta.create({
          data: {
            postId: autosave.id,
            metaKey: '_menu_item_url',
            metaValue: String(command.url),
          },
        });
      }
    }

    return {
      id: autosave.id,
      parentId: autosave.parentId!,
      title: autosave.title,
      author: autosave.authorId,
    };
  }
}
