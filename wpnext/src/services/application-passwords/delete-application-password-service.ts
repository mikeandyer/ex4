import { PrismaClient } from '@generated/prisma';
import { checkApplicationPasswordPermission } from './application-password-permissions';

export interface DeleteApplicationPasswordCommand {
  requesterId: string | null;
  requesterRole: string;
  userId: string;
  uuid: string;
}

export class DeleteApplicationPasswordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: DeleteApplicationPasswordCommand): Promise<void> {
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

    const existing = await this.prisma.applicationPassword.findFirst({
      where: { id: command.uuid, userId: command.userId },
    });
    if (!existing) {
      throw new Error('application password not found');
    }

    await this.prisma.applicationPassword.delete({
      where: { id: command.uuid },
    });
  }
}
