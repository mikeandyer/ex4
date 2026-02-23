import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteBlockCommand {
  blockId: string;
  requesterId: string | null;
  requesterRole: string;
}

export class ForceDeleteBlockService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteBlockCommand): Promise<void> {
    const existing = await this.prisma.post.findFirst({
      where: { id: command.blockId, type: 'WP_BLOCK' },
    });
    if (!existing) throw new Error('block not found');
    try {
      await this.prisma.post.delete({
        where: { id: command.blockId },
      });
    } catch (e) {
      if (e && typeof e === 'object' && 'code' in e && (e as { code: string }).code === 'P2025') {
        throw new Error('block not found');
      }
      throw e;
    }
  }
}
