import { PrismaClient } from '@generated/prisma';

export interface QueryRevisionCommand {
  revisionId: string;
  parentPostId: string;
  context: string;
}

const VALID_CONTEXTS = ['view', 'edit', 'embed'];

export class QueryRevisionService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryRevisionCommand): Promise<Record<string, unknown>> {
    const { revisionId, parentPostId, context } = cmd;

    if (!VALID_CONTEXTS.includes(context)) {
      throw new Error('invalid context');
    }

    const revision = await this.prisma.post.findFirst({
      where: {
        id: revisionId,
        parentId: parentPostId,
        type: 'REVISION',
      },
      include: { author: true },
    });

    if (!revision) {
      throw new Error('revision not found');
    }

    const base: Record<string, unknown> = {
      id: revision.id,
      parent: revision.parentId,
      title: { raw: revision.title, rendered: revision.title },
      content: { raw: revision.content, rendered: revision.content ?? '' },
      excerpt: { raw: revision.excerpt, rendered: revision.excerpt ?? '' },
    };

    if (context === 'view') {
      return {
        ...base,
        title: { rendered: revision.title },
        content: { rendered: revision.content ?? '' },
        excerpt: { rendered: revision.excerpt ?? '' },
      };
    }

    if (context === 'embed') {
      return {
        id: revision.id,
        parent: revision.parentId,
        title: { rendered: revision.title },
        excerpt: { rendered: revision.excerpt ?? '' },
      };
    }

    return base;
  }
}
