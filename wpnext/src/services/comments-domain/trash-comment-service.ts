import { PrismaClient } from '@generated/prisma';

export interface TrashCommentCommand {
  commentId: string;
  requesterId?: string | null;
  requesterRole?: string;
}

export interface TrashCommentResult {
  id: string;
}

export class TrashCommentService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: TrashCommentCommand): Promise<TrashCommentResult> {
    const commentId = cmd.commentId;
    const comment = await this.prisma.comment.findUnique({
      where: { id: commentId },
    });
    if (!comment) {
      throw new Error('comment not found');
    }

    try {
      await this.prisma.comment.update({
        where: { id: commentId },
        data: { status: 'TRASH' as any },
      });
    } catch (e) {
      if (e && typeof e === 'object' && 'code' in e && (e as { code: string }).code === 'P2025') {
        throw new Error('comment not found');
      }
      throw e;
    }

    return { id: commentId };
  }
}
