import { PrismaClient } from '@generated/prisma';

const EDITOR_PLUS = ['ADMINISTRATOR', 'EDITOR'];

export interface QueryCommentAccessCommand {
  commentId?: string;
  requesterId?: string | null;
  requesterRole?: string;
  context?: string;
}

export class QueryCommentAccessService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryCommentAccessCommand): Promise<{ allowed: boolean }> {
    const commentId = cmd.commentId;
    const requesterId = cmd.requesterId;
    const requesterRole = cmd.requesterRole;
    const context = cmd.context ?? 'view';
    if (!commentId) throw new Error('comment not found');
    const comment = await this.prisma.comment.findUnique({
      where: { id: commentId },
      include: { post: true },
    });
    if (!comment) throw new Error('comment not found');
    if (context === 'edit') {
      if (!requesterId) throw new Error('authentication required');
      if (!EDITOR_PLUS.includes(requesterRole ?? '')) throw new Error('permission denied');
    }
    if (comment.status === 'APPROVE' && comment.post.status === 'PUBLISH') {
      return { allowed: true };
    }
    if (comment.status === 'HOLD' || comment.status === 'SPAM' || comment.status === 'TRASH') {
      if (requesterRole && EDITOR_PLUS.includes(requesterRole)) return { allowed: true };
      throw new Error('comment not found');
    }
    return { allowed: true };
  }
}
