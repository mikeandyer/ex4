import { PrismaClient } from '@generated/prisma';
import { checkApplicationPasswordPermission } from './application-password-permissions';

export interface DeleteAllApplicationPasswordsCommand {
  requesterId: string | null;
  requesterRole: string;
  userId: string;
}

export interface DeleteAllApplicationPasswordsResult {
  count: number;
}

export class DeleteAllApplicationPasswordsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(
    command: DeleteAllApplicationPasswordsCommand,
  ): Promise<DeleteAllApplicationPasswordsResult> {
    await checkApplicationPasswordPermission(
      this.prisma,
      command.requesterId,
      command.requesterRole,
      command.userId,
    );

    if (!command.userId) {
      throw new Error('user_id required');
    }

    const targetUser = await this.prisma.user.findUnique({
      where: { id: command.userId },
    });
    if (!targetUser) {
      throw new Error('user not found');
    }

    const result = await this.prisma.applicationPassword.deleteMany({
      where: { userId: command.userId },
    });

    return { count: result.count };
  }
}
