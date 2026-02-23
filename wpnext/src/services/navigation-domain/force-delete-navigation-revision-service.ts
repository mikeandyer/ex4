import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteNavigationRevisionCommand {
  parentId: string;
  revisionId: string;
}

export interface ForceDeleteNavigationRevisionResult {
  id: string;
  parent: string;
}

export class ForceDeleteNavigationRevisionService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteNavigationRevisionCommand): Promise<ForceDeleteNavigationRevisionResult> {
    const parentId = command.parentId;
    const revisionId = command.revisionId;
    if (!parentId || !revisionId) throw new Error('parentId and revisionId are required');

    const navigation = await this.prisma.post.findFirst({
      where: { id: parentId, type: 'WP_NAVIGATION' },
    });
    if (!navigation) throw new Error('navigation not found');

    const revision = await this.prisma.post.findFirst({
      where: { id: revisionId, parentId, type: 'REVISION' },
    });
    if (!revision) throw new Error('revision not found');

    await this.prisma.post.delete({ where: { id: revisionId } });

    return { id: revisionId, parent: parentId };
  }
}
