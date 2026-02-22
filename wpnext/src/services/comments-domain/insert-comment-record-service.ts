import { PrismaClient } from '@generated/prisma';

export interface InsertCommentRecordCommand {
  postId: string;
  content: string;
  authorId?: string | null;
  authorName?: string;
  authorEmail?: string;
  parentId?: string | null;
  status?: string;
}

export interface InsertCommentRecordResult {
  id: string;
  statusCode: number;
  location: string;
}

const STATUS_MAP: Record<string, string> = {
  approve: 'APPROVE', hold: 'HOLD', spam: 'SPAM', trash: 'TRASH',
};

export class InsertCommentRecordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: InsertCommentRecordCommand): Promise<InsertCommentRecordResult> {
    if (!command.content || command.content.trim() === '') {
      throw new Error('content is required');
    }
    const post = await this.prisma.post.findFirst({ where: { id: command.postId } });
    if (!post) throw new Error('post not found');

    const status = STATUS_MAP[command.status ?? 'hold'] ?? 'HOLD';

    const comment = await this.prisma.comment.create({
      data: {
        postId: command.postId,
        content: command.content,
        authorId: command.authorId ?? null,
        authorName: command.authorName ?? '',
        authorEmail: command.authorEmail ?? '',
        parentId: command.parentId ?? null,
        status: status as any,
      },
    });

    return {
      id: comment.id,
      statusCode: 201,
      location: `/api/comments/${comment.id}`,
    };
  }
}
