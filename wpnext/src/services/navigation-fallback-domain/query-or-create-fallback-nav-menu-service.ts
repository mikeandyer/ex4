import { PrismaClient } from '@generated/prisma';

export interface QueryOrCreateFallbackNavMenuCommand {
  requesterId?: string;
}

export class QueryOrCreateFallbackNavMenuService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryOrCreateFallbackNavMenuCommand): Promise<unknown> {
    const authorId = cmd.requesterId;
    if (!authorId) throw new Error('requesterId required');
    const published = await this.prisma.post.findFirst({
      where: { type: 'WP_NAVIGATION', status: 'PUBLISH' },
      orderBy: { createdAt: 'asc' },
    });
    if (published) {
      return { id: published.id };
    }
    const slug = `fallback-nav-${Date.now()}`;
    const nav = await this.prisma.post.create({
      data: {
        authorId,
        title: 'Fallback Navigation',
        slug,
        type: 'WP_NAVIGATION',
        format: 'STANDARD',
        commentStatus: 'OPEN',
        pingStatus: 'OPEN',
        status: 'PUBLISH',
      },
    });
    return { id: nav.id };
  }
}
