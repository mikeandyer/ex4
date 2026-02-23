import { PrismaClient } from '@generated/prisma';
import { Prisma } from '@generated/prisma/client';

export interface ApplyCommentQueryFiltersCommand {
  status?: string;
  post?: string;
  author?: string;
  parent?: number | string;
  search?: string;
  type?: string;
  after?: string;
  before?: string;
}

export interface ApplyCommentQueryFiltersResult {
  items: { id: string }[];
}

const STATUS_MAP: Record<string, string> = {
  approve: 'APPROVE',
  hold: 'HOLD',
  spam: 'SPAM',
  trash: 'TRASH',
};

const TYPE_MAP: Record<string, string> = {
  comment: 'COMMENT',
  pingback: 'PINGBACK',
  trackback: 'TRACKBACK',
};

export class ApplyCommentQueryFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplyCommentQueryFiltersCommand): Promise<ApplyCommentQueryFiltersResult> {
    const { status, post, author, parent, search, type, after, before } = command;

    const where: Prisma.CommentWhereInput = {};

    if (status) {
      const s = STATUS_MAP[status] ?? status;
      where.status = s as any;
    }

    if (post) {
      where.postId = post;
    }

    if (author) {
      const authorUser = await this.prisma.user.findFirst({
        where: { OR: [{ username: author }, { slug: author }, { id: author }] },
        select: { id: true },
      });
      if (authorUser) {
        where.authorId = authorUser.id;
      }
    }

    if (parent !== undefined) {
      if (parent === 0 || parent === '0') {
        where.parentId = null;
      } else {
        where.parentId = String(parent);
      }
    }

    if (search) {
      where.content = { contains: search, mode: 'insensitive' };
    }

    if (type) {
      const t = TYPE_MAP[type] ?? type;
      where.type = t as any;
    }

    if (after || before) {
      where.createdAt = {};
      if (after) {
        (where.createdAt as Prisma.DateTimeFilter).gte = new Date(after);
      }
      if (before) {
        (where.createdAt as Prisma.DateTimeFilter).lte = new Date(before);
      }
    }

    const items = await this.prisma.comment.findMany({
      where,
      select: { id: true },
      orderBy: { createdAt: 'desc' },
    });

    return { items };
  }
}
