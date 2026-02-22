import { PrismaClient } from '@generated/prisma';

export interface InsertPageRecordCommand {
  pageId?: string;
  title: string;
  authorId: string;
  status?: string;
  parent?: string;
  menuOrder?: number;
  password?: string | null;
  date?: string;
  template?: string;
}

export interface InsertPageRecordResult {
  id: string;
  statusCode: number;
  location: string;
}

const STATUS_MAP: Record<string, string> = {
  draft: 'DRAFT', publish: 'PUBLISH', future: 'FUTURE',
  pending: 'PENDING', private: 'PRIVATE', trash: 'TRASH',
};

function toSlug(s: string): string {
  return s.toLowerCase().replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '') || 'untitled';
}

export class InsertPageRecordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: InsertPageRecordCommand): Promise<InsertPageRecordResult> {
    const status = STATUS_MAP[command.status ?? 'draft'] ?? 'DRAFT';
    let slug = toSlug(command.title);
    for (let i = 2; ; i++) {
      const existing = await this.prisma.post.findUnique({
        where: { slug_type: { slug, type: 'PAGE' } },
      });
      if (!existing) break;
      slug = `${toSlug(command.title)}-${i}`;
    }
    const parentId = command.parent && command.parent !== '0' ? command.parent : null;

    const post = await this.prisma.post.create({
      data: {
        authorId: command.authorId,
        title: command.title,
        slug,
        status: status as any,
        type: 'PAGE' as any,
        format: 'STANDARD' as any,
        commentStatus: 'OPEN' as any,
        pingStatus: 'OPEN' as any,
        parentId,
        menuOrder: command.menuOrder ?? 0,
        password: command.password ?? null,
        template: command.template ?? '',
        publishedAt: command.date
          ? new Date(command.date.endsWith('Z') || /[+-]\d{2}:\d{2}$/.test(command.date) ? command.date : command.date + 'Z')
          : null,
      },
    });

    return {
      id: post.id,
      statusCode: 201,
      location: `/api/pages/${post.id}`,
    };
  }
}
