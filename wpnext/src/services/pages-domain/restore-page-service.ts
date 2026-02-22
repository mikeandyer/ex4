import { PrismaClient } from '@generated/prisma';

export interface RestorePageCommand {
  pageId: string;
  requesterId: string | null;
  requesterRole: string;
}

export class RestorePageService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: RestorePageCommand): Promise<void> {
    const existing = await this.prisma.post.findFirst({
      where: { id: command.pageId, type: 'PAGE' },
    });
    if (!existing) throw new Error('page not found');
    await this.prisma.post.update({
      where: { id: command.pageId },
      data: { status: 'DRAFT' as any },
    });
  }
}
