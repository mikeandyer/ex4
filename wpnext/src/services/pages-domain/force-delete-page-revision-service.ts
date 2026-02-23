import { PrismaClient } from '@generated/prisma';

export interface ForceDeletePageRevisionCommand {
  parentId: string;
  revisionId: string;
}

export interface ForceDeletePageRevisionResult {
  id: string;
  parent: string;
}

export class ForceDeletePageRevisionService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeletePageRevisionCommand): Promise<ForceDeletePageRevisionResult> {
    const parentId = command.parentId;
    const revisionId = command.revisionId;
    if (!revisionId) throw new Error('revision_id is required');
    if (!parentId) throw new Error('parent_id is required');

    const page = await this.prisma.post.findFirst({
      where: { id: parentId, type: 'PAGE' },
    });
    if (!page) throw new Error('page not found');

    const revision = await this.prisma.post.findFirst({
      where: { id: revisionId, parentId, type: 'REVISION' },
    });
    if (!revision) throw new Error('revision not found');

    await this.prisma.post.delete({ where: { id: revisionId } });

    return { id: revisionId, parent: parentId };
  }
}
