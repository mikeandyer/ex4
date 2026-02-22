import { PrismaClient } from '@generated/prisma';

export interface QueryNavigationCommand {
  navigationId?: string;
}

export class QueryNavigationService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryNavigationCommand): Promise<unknown> {
    const navigationId = cmd.navigationId ?? cmd['導航'] ?? cmd['navigationRef'];
    if (!navigationId) throw new Error('navigation not found');
    const nav = await this.prisma.post.findFirst({
      where: { id: navigationId, type: 'WP_NAVIGATION' },
      include: { author: true },
    });
    if (!nav) throw new Error('navigation not found');
    return {
      id: nav.id,
      title: nav.title,
      slug: nav.slug,
      status: nav.status,
      content: nav.content,
      authorId: nav.authorId,
    };
  }
}
