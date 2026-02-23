import { PrismaClient } from '@generated/prisma';

export interface UpdatePostCommentCountCommand {
  post_id: string;
}

export class UpdatePostCommentCountService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: UpdatePostCommentCountCommand): Promise<void> {
    const postId = command.post_id;
    if (!postId || postId.trim() === '') {
      throw new Error('post_id is required');
    }

    const post = await this.prisma.post.findFirst({
      where: { id: postId, type: 'POST' },
    });
    if (!post) {
      throw new Error('post not found');
    }

    const count = await this.prisma.comment.count({
      where: { postId, status: 'APPROVE' },
    });

    await this.prisma.postMeta.upsert({
      where: { postId_metaKey: { postId, metaKey: 'comment_count' } },
      update: { metaValue: String(count) },
      create: {
        id: crypto.randomUUID(),
        postId,
        metaKey: 'comment_count',
        metaValue: String(count),
      },
    });
  }
}
