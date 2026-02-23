import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteTemplatePartRevisionCommand {
  parentId?: string;
  revisionId?: string;
}

export interface ForceDeleteTemplatePartRevisionResult {
  id: string;
  parent: string;
}

export class ForceDeleteTemplatePartRevisionService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteTemplatePartRevisionCommand): Promise<ForceDeleteTemplatePartRevisionResult> {
    const revisionId = command.revisionId;
    if (!revisionId) throw new Error('revision not found');

    const revision = await this.prisma.post.findFirst({
      where: { id: revisionId, type: 'REVISION' },
      include: { parent: true },
    });
    if (!revision || !revision.parentId) throw new Error('revision not found');
    if (revision.parent?.type !== 'WP_TEMPLATE_PART') throw new Error('revision not found');

    const parentId = revision.parentId;
    await this.prisma.post.delete({ where: { id: revisionId } });

    return { id: revisionId, parent: parentId };
  }
}
