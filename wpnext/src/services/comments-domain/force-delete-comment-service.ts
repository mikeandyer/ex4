import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteCommentCommand {
  commentId: string;
  requesterId: string | null;
  requesterRole: string;
}

export class ForceDeleteCommentService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteCommentCommand): Promise<void> {
    const { commentId, requesterId, requesterRole } = command;
    if (!commentId) throw new Error('comment not found');

    if (!requesterId) throw new Error('authentication required');

    const editorRoles = ['ADMINISTRATOR', 'EDITOR'];
    if (!editorRoles.includes(requesterRole)) {
      throw new Error('permission denied');
    }

    const comment = await this.prisma.comment.findUnique({ where: { id: commentId } });
    if (!comment) throw new Error('comment not found');

    await this.prisma.comment.delete({ where: { id: commentId } });
  }
}
