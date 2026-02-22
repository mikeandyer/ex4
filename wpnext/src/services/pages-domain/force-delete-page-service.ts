import { PrismaClient } from '@generated/prisma';

export interface ForceDeletePageCommand {
  pageId: string;
  requesterId: string | null;
  requesterRole: string;
}

export class ForceDeletePageService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeletePageCommand): Promise<void> {
    const existing = await this.prisma.post.findFirst({
      where: { id: command.pageId, type: 'PAGE' },
    });
    if (!existing) throw new Error('page not found');
    await this.prisma.post.delete({
      where: { id: command.pageId },
    });
  }
}
