import { PrismaClient } from '@generated/prisma';

export interface RestoreNavigationCommand {
  navigationId?: string | null;
  requesterId?: string | null;
  requesterRole?: string;
}

export class RestoreNavigationService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: RestoreNavigationCommand): Promise<{ id: string }> {
    const navigationId = command.navigationId;
    if (!navigationId) throw new Error('navigation not found');

    const nav = await this.prisma.post.findFirst({
      where: { id: navigationId, type: 'WP_NAVIGATION' },
    });
    if (!nav) throw new Error('navigation not found');

    await this.prisma.post.update({
      where: { id: navigationId },
      data: { status: 'DRAFT' as any },
    });
    return { id: navigationId };
  }
}
