import { PrismaClient } from '@generated/prisma';

export interface QueryBlockCommand {
  blockId?: string;
  區塊?: string;
}

export class QueryBlockService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryBlockCommand): Promise<unknown> {
    const blockId = cmd.blockId ?? cmd['區塊'] ?? cmd['blockRef'];
    if (!blockId) throw new Error('block not found');
    const block = await this.prisma.post.findFirst({
      where: { id: blockId, type: 'WP_BLOCK' },
      include: { author: true },
    });
    if (!block) throw new Error('block not found');
    return {
      id: block.id,
      title: block.title,
      slug: block.slug,
      status: block.status,
      content: block.content,
      password: block.password,
      authorId: block.authorId,
      author: block.author,
    };
  }
}
