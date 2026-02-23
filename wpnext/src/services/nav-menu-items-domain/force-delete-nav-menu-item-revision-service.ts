import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteNavMenuItemRevisionCommand {
  parentId: string;
  revisionId: string;
}

export interface ForceDeleteNavMenuItemRevisionResult {
  id: string;
  parent: string;
}

export class ForceDeleteNavMenuItemRevisionService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteNavMenuItemRevisionCommand): Promise<ForceDeleteNavMenuItemRevisionResult> {
    const parentId = command.parentId;
    const revisionId = command.revisionId;
    if (!parentId || !revisionId) throw new Error('parentId and revisionId are required');

    const menuItem = await this.prisma.post.findFirst({
      where: { id: parentId, type: 'NAV_MENU_ITEM' },
    });
    if (!menuItem) throw new Error('menu item not found');

    const revision = await this.prisma.post.findFirst({
      where: { id: revisionId, parentId, type: 'REVISION' },
    });
    if (!revision) throw new Error('revision not found');

    await this.prisma.post.delete({ where: { id: revisionId } });

    return { id: revisionId, parent: parentId };
  }
}
