import { PrismaClient } from '@generated/prisma';
import { checkApplicationPasswordPermission } from './application-password-permissions';

export interface GetApplicationPasswordCommand {
  requesterId: string | null;
  requesterRole: string;
  userId: string;
  uuid: string;
}

export interface GetApplicationPasswordResult {
  id: string;
  appId: string | null;
  name: string;
  createdAt: Date;
  lastUsed: Date | null;
  lastIp: string | null;
}

export class GetApplicationPasswordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(
    command: GetApplicationPasswordCommand,
  ): Promise<GetApplicationPasswordResult> {
    await checkApplicationPasswordPermission(
      this.prisma,
      command.requesterId,
      command.requesterRole,
      command.userId,
    );

    if (!command.userId) {
      throw new Error('user_id required');
    }
    if (!command.uuid) {
      throw new Error('uuid required');
    }

    const targetUser = await this.prisma.user.findUnique({
      where: { id: command.userId },
    });
    if (!targetUser) {
      throw new Error('user not found');
    }

    const row = await this.prisma.applicationPassword.findFirst({
      where: { id: command.uuid, userId: command.userId },
    });
    if (!row) {
      throw new Error('application password not found');
    }

    return {
      id: row.id,
      appId: row.appId,
      name: row.name,
      createdAt: row.createdAt,
      lastUsed: row.lastUsed,
      lastIp: row.lastIp,
    };
  }
}
