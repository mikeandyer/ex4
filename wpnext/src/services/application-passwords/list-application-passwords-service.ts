import { PrismaClient } from '@generated/prisma';
import { checkApplicationPasswordPermission } from './application-password-permissions';

export interface ListApplicationPasswordsCommand {
  requesterId: string | null;
  requesterRole: string;
  userId: string;
  context?: string;
}

export interface ListApplicationPasswordsResult {
  items: Array<{
    id: string;
    appId: string | null;
    name: string;
    createdAt: Date;
    lastUsed: Date | null;
    lastIp: string | null;
  }>;
}

const VALID_CONTEXTS = ['view', 'edit', 'embed'];

export class ListApplicationPasswordsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(
    command: ListApplicationPasswordsCommand,
  ): Promise<ListApplicationPasswordsResult> {
    await checkApplicationPasswordPermission(
      this.prisma,
      command.requesterId,
      command.requesterRole,
      command.userId,
    );

    if (!command.userId) {
      throw new Error('user_id required');
    }

    if (command.context && !VALID_CONTEXTS.includes(command.context)) {
      throw new Error('invalid context');
    }

    const targetUser = await this.prisma.user.findUnique({
      where: { id: command.userId },
    });
    if (!targetUser) {
      throw new Error('user not found');
    }

    const rows = await this.prisma.applicationPassword.findMany({
      where: { userId: command.userId },
      orderBy: { createdAt: 'asc' },
    });

    return {
      items: rows.map((r) => ({
        id: r.id,
        appId: r.appId,
        name: r.name,
        createdAt: r.createdAt,
        lastUsed: r.lastUsed,
        lastIp: r.lastIp,
      })),
    };
  }
}
