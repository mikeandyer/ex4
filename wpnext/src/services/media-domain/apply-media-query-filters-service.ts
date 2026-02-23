import { PrismaClient } from '@generated/prisma';
import { Prisma } from '@generated/prisma/client';

export interface ApplyMediaQueryFiltersCommand {
  mediaType?: string;
  status?: string;
  mimeType?: string;
  author?: string;
  authorExclude?: string;
  search?: string;
  after?: string;
  before?: string;
  parent?: number | string;
}

export interface ApplyMediaQueryFiltersResult {
  items: { id: string }[];
  total?: number;
}

const VALID_MEDIA_TYPES = ['image', 'audio', 'video', 'application'];
const VALID_STATUSES = ['inherit', 'private', 'trash'];

function mimePrefixForMediaType(mt: string): string {
  if (mt === 'image') return 'image/';
  if (mt === 'audio') return 'audio/';
  if (mt === 'video') return 'video/';
  if (mt === 'application') return 'application/';
  return '';
}

export class ApplyMediaQueryFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplyMediaQueryFiltersCommand): Promise<ApplyMediaQueryFiltersResult> {
    if (command.mediaType && !VALID_MEDIA_TYPES.includes(command.mediaType)) {
      throw new Error('invalid media_type parameter');
    }
    if (command.status && !VALID_STATUSES.includes(command.status)) {
      throw new Error('invalid status parameter');
    }

    const where: Prisma.PostWhereInput = { type: 'ATTACHMENT' };

    if (command.mediaType) {
      const prefix = mimePrefixForMediaType(command.mediaType);
      where.mimeType = { startsWith: prefix };
    }
    if (command.mimeType) {
      where.mimeType = command.mimeType;
    }
    if (command.author) {
      where.authorId = command.author;
    }
    if (command.authorExclude) {
      where.authorId = { not: command.authorExclude };
    }
    if (command.search) {
      where.OR = [
        { title: { contains: command.search, mode: 'insensitive' } },
        {
          meta: {
            some: {
              metaKey: '_wp_attached_file',
              metaValue: { contains: command.search, mode: 'insensitive' },
            },
          },
        },
      ];
    }
    if (command.after || command.before) {
      where.createdAt = {};
      if (command.after) {
        (where.createdAt as Prisma.DateTimeFilter).gte = new Date(command.after);
      }
      if (command.before) {
        (where.createdAt as Prisma.DateTimeFilter).lte = new Date(command.before);
      }
    }
    if (command.parent !== undefined) {
      if (command.parent === 0 || command.parent === '0') {
        where.parentId = null;
      } else {
        where.parentId = String(command.parent);
      }
    }
    if (command.status) {
      const statusMap: Record<string, string> = {
        inherit: 'INHERIT',
        private: 'PRIVATE',
        trash: 'TRASH',
      };
      where.status = statusMap[command.status] as any;
    }

    const [items, total] = await Promise.all([
      this.prisma.post.findMany({
        where,
        select: { id: true },
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.post.count({ where }),
    ]);

    return { items, total };
  }
}
