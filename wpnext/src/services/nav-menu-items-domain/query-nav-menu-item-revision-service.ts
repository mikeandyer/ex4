import { PrismaClient } from '@generated/prisma';

export interface QueryNavMenuItemRevisionCommand {
  parentId?: string;
  revisionId?: string;
}

export class QueryNavMenuItemRevisionService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryNavMenuItemRevisionCommand): Promise<unknown> {
    const parentId = cmd.parentId ?? cmd['parentRef'];
    const revisionId = cmd.revisionId ?? cmd['revisionRef'];
    if (!parentId || !revisionId) throw new Error('parent or revision not found');
    const revision = await this.prisma.post.findFirst({
      where: {
        id: revisionId,
        parentId,
        type: 'REVISION',
      },
      include: { author: true },
    });
    if (!revision) throw new Error('revision not found');
    return {
      id: revision.id,
      parentId: revision.parentId,
      title: revision.title,
      content: revision.content,
      authorId: revision.authorId,
    };
  }
}
