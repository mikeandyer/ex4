import { PrismaClient } from '@generated/prisma';

export interface TrashBlockCommand {
  blockId: string;
  requesterId?: string | null;
  requesterRole?: string;
}

export class TrashBlockService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: TrashBlockCommand): Promise<{ id: string }> {
    const { blockId, requesterId, requesterRole } = command;
    if (!blockId || blockId.trim() === '') throw new Error('block not found');

    if (requesterId === null || requesterId === undefined || requesterId === '') {
      throw new Error('authentication required');
    }
    const allowedRoles = ['ADMINISTRATOR', 'EDITOR'];
    if (!requesterRole || !allowedRoles.includes(requesterRole.toUpperCase())) {
      throw new Error('permission denied');
    }

    const block = await this.prisma.post.findFirst({
      where: { id: blockId, type: 'WP_BLOCK' },
    });
    if (!block) throw new Error('block not found');

    const previousStatus = block.status;
    await this.prisma.postMeta.upsert({
      where: { postId_metaKey: { postId: blockId, metaKey: '_wp_trash_meta_status' } },
      update: { metaValue: previousStatus },
      create: {
        id: crypto.randomUUID(),
        postId: blockId,
        metaKey: '_wp_trash_meta_status',
        metaValue: previousStatus,
      },
    });
    await this.prisma.post.update({
      where: { id: blockId },
      data: { status: 'TRASH' as any },
    });
    return { id: blockId };
  }
}
