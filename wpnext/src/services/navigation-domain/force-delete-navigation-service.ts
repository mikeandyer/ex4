import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteNavigationCommand {
  navigationId?: string | null;
  requesterId?: string | null;
  requesterRole?: string;
}

export class ForceDeleteNavigationService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteNavigationCommand): Promise<void> {
    const navigationId = command.navigationId;
    if (!navigationId) throw new Error('navigation not found');

    const nav = await this.prisma.post.findFirst({
      where: { id: navigationId, type: 'WP_NAVIGATION' },
    });
    if (!nav) throw new Error('navigation not found');

    try {
      await this.prisma.post.delete({
        where: { id: navigationId },
      });
    } catch (e) {
      if (e && typeof e === 'object' && 'code' in e && (e as { code: string }).code === 'P2025') {
        throw new Error('navigation not found');
      }
      throw e;
    }
  }
}
