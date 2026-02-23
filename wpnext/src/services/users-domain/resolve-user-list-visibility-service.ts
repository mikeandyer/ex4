import { PrismaClient } from '@generated/prisma';

export interface ResolveUserListVisibilityCommand {
  requesterId?: string | null;
  requesterRole?: string | null;
  context?: string;
  requestedRoles?: string[];
}

export interface ResolveUserListVisibilityResult {
  userIds: string[];
}

export class ResolveUserListVisibilityService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ResolveUserListVisibilityCommand): Promise<ResolveUserListVisibilityResult> {
    const { requesterId, requesterRole, context = 'view', requestedRoles } = command;

    if (context === 'edit') {
      if (requesterId == null || requesterId === '' || requesterRole == null || requesterRole === '') {
        throw new Error('authentication required');
      }
      if (requesterRole !== 'ADMINISTRATOR') {
        throw new Error('permission denied');
      }
    }

    if (requestedRoles != null && requestedRoles.length > 0) {
      if (requesterId == null || requesterId === '' || requesterRole == null || requesterRole === '') {
        throw new Error('authentication required');
      }
      if (requesterRole !== 'ADMINISTRATOR') {
        throw new Error('permission denied');
      }
    }

    if (requesterRole === 'ADMINISTRATOR') {
      const users = await this.prisma.user.findMany({ select: { id: true } });
      return { userIds: users.map((u) => u.id) };
    }

    const usersWithPublishedPosts = await this.prisma.user.findMany({
      where: {
        posts: {
          some: { status: 'PUBLISH', type: 'POST' },
        },
      },
      select: { id: true },
    });
    return { userIds: usersWithPublishedPosts.map((u) => u.id) };
  }
}
