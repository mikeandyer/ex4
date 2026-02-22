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
    await this.prisma.post.delete({
      where: { id: command.blockId },
    });
  }
}
