import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteUserCommand {
  userId: string;
  force: boolean;
  reassign: string;
}

export interface ForceDeleteUserResult {
  deleted: boolean;
  previous: { username: string; name?: string };
}

export class ForceDeleteUserService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteUserCommand): Promise<ForceDeleteUserResult> {
    const { userId, force, reassign } = command;

    if (force !== true) throw new Error('force is required to delete a user');
    if (!reassign) throw new Error('reassign is required');

    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user) throw new Error('user not found');

    const reassignUser = await this.prisma.user.findUnique({ where: { id: reassign } });
    if (!reassignUser) throw new Error('reassign user not found');

    if (userId === reassign) throw new Error('reassign cannot be the same as user to delete');

    const previous = {
      username: user.username,
      name: user.displayName ?? undefined,
    };

    await this.prisma.$transaction(async (tx) => {
      await tx.post.updateMany({ where: { authorId: userId }, data: { authorId: reassign } });
      await tx.comment.updateMany({ where: { authorId: userId }, data: { authorId: reassign } });
      await tx.userMeta.deleteMany({ where: { userId } });
      await tx.applicationPassword.deleteMany({ where: { userId } });
      await tx.user.delete({ where: { id: userId } });
    });

    return { deleted: true, previous };
  }
}
