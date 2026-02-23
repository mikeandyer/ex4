import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteTemplateRevisionCommand {
  parentId?: string;
  revisionId?: string;
}

export interface ForceDeleteTemplateRevisionResult {
  id: string;
  parent: string | number;
}

export class ForceDeleteTemplateRevisionService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteTemplateRevisionCommand): Promise<ForceDeleteTemplateRevisionResult> {
    const revisionId = command.revisionId;
    if (!revisionId) throw new Error('revision not found');

    const revision = await this.prisma.post.findFirst({
      where: { id: revisionId, type: 'REVISION' },
      include: { parent: { include: { meta: true } } },
    });
    if (!revision || !revision.parentId) throw new Error('revision not found');
    if (revision.parent?.type !== 'WP_TEMPLATE') throw new Error('revision not found');

    const parentId = revision.parentId;
    const wpIdMeta = revision.parent?.meta?.find((m) => m.metaKey === '_template_wp_id');
    const parentVal = wpIdMeta?.metaValue ? Number(wpIdMeta.metaValue) : parentId;

    await this.prisma.post.delete({ where: { id: revisionId } });

    return { id: revisionId, parent: parentVal };
  }
}
