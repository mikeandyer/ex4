import { PrismaClient } from '@generated/prisma';

export interface TrashPageCommand {
  pageId: string;
  requesterId: string | null;
  requesterRole: string;
}

export class TrashPageService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: TrashPageCommand): Promise<void> {
    const existing = await this.prisma.post.findFirst({
      where: { id: command.pageId, type: 'PAGE' },
    });
    if (!existing) throw new Error('page not found');
    await this.prisma.post.update({
      where: { id: command.pageId },
      data: { status: 'TRASH' as any },
    });
  }
}
