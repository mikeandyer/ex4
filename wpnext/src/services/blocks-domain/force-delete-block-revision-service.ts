import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteBlockRevisionCommand {
  parentBlockId: string;
  revisionId: string;
}

export interface ForceDeleteBlockRevisionResult {
  id: string;
  parent: string;
}

export class ForceDeleteBlockRevisionService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteBlockRevisionCommand): Promise<ForceDeleteBlockRevisionResult> {
    const parentBlockId = command.parentBlockId;
    const revisionId = command.revisionId;
    if (!parentBlockId || !revisionId) throw new Error('parentBlockId and revisionId are required');

    const block = await this.prisma.post.findFirst({
      where: { id: parentBlockId, type: 'WP_BLOCK' },
    });
    if (!block) throw new Error('block not found');

    const revision = await this.prisma.post.findFirst({
      where: { id: revisionId, parentId: parentBlockId, type: 'REVISION' },
    });
    if (!revision) throw new Error('revision not found');

    await this.prisma.post.delete({ where: { id: revisionId } });

    return { id: revisionId, parent: parentBlockId };
  }
}
