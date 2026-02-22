import { PrismaClient } from '@generated/prisma';
import { checkApplicationPasswordPermission } from './application-password-permissions';

export interface UpdateApplicationPasswordCommand {
  requesterId: string | null;
  requesterRole: string;
  userId: string;
  uuid: string;
  name: string;
}

export interface UpdateApplicationPasswordResult {
  id: string;
  appId: string | null;
  name: string;
  createdAt: Date;
}

export class UpdateApplicationPasswordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(
    command: UpdateApplicationPasswordCommand,
  ): Promise<UpdateApplicationPasswordResult> {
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

    const nameTrimmed = command.name?.trim() ?? '';
    if (nameTrimmed.length === 0) {
      throw new Error('name required');
    }

    const targetUser = await this.prisma.user.findUnique({
      where: { id: command.userId },
    });
    if (!targetUser) {
      throw new Error('user not found');
    }

    const existing = await this.prisma.applicationPassword.findFirst({
      where: { id: command.uuid, userId: command.userId },
    });
    if (!existing) {
      throw new Error('application password not found');
    }

    const updated = await this.prisma.applicationPassword.update({
      where: { id: command.uuid },
      data: { name: nameTrimmed },
    });

    return {
      id: updated.id,
      appId: updated.appId,
      name: updated.name,
      createdAt: updated.createdAt,
    };
  }
}
