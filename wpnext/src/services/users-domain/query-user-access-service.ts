import { PrismaClient } from '@generated/prisma';

export interface QueryUserAccessCommand {
  userId?: string;
  requesterId?: string | null;
  requesterRole?: string;
  isMeEndpoint?: boolean;
}

export class QueryUserAccessService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryUserAccessCommand): Promise<{ allowed: boolean }> {
    const userId = cmd.userId;
    const requesterId = cmd.requesterId;
    const requesterRole = cmd.requesterRole;
    const isMeEndpoint = cmd.isMeEndpoint ?? false;
    if (!userId) throw new Error('user not found');
    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user) throw new Error('user not found');
    if (isMeEndpoint && !requesterId) throw new Error('authentication required');
    if (requesterId && userId === requesterId) return { allowed: true };
    const publishedCount = await this.prisma.post.count({
      where: { authorId: userId, type: 'POST', status: 'PUBLISH' },
    });
    if (publishedCount > 0) return { allowed: true };
    if (requesterRole === 'ADMINISTRATOR') return { allowed: true };
    throw new Error('user not found');
  }
}
