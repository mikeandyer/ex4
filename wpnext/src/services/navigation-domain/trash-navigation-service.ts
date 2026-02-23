import { PrismaClient } from '@generated/prisma';

export interface TrashNavigationCommand {
  navigationId?: string | null;
  requesterId?: string | null;
  requesterRole?: string;
}

export class TrashNavigationService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: TrashNavigationCommand): Promise<{ id: string }> {
    const navigationId = command.navigationId;
    if (!navigationId) throw new Error('navigation not found');

    const nav = await this.prisma.post.findFirst({
      where: { id: navigationId, type: 'WP_NAVIGATION' },
    });
    if (!nav) throw new Error('navigation not found');

    await this.prisma.post.update({
      where: { id: navigationId },
      data: { status: 'TRASH' as any },
    });
    return { id: navigationId };
  }
}
