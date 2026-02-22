import { PrismaClient } from '@generated/prisma';

export interface InsertBlockRecordCommand {
  requesterId: string | null;
  title: string;
  status?: string;
  content?: string;
  password?: string | null;
  date?: string;
  meta?: Record<string, string>;
}

export interface InsertBlockRecordResult {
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

export class InsertBlockRecordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: InsertBlockRecordCommand): Promise<InsertBlockRecordResult> {
    if (!command.title || command.title.trim() === '') {
      throw new Error('title is required');
    }
    const status = STATUS_MAP[command.status ?? 'draft'] ?? 'DRAFT';
    let slug = toSlug(command.title);
    for (let i = 2; ; i++) {
      const existing = await this.prisma.post.findUnique({
        where: { slug_type: { slug, type: 'WP_BLOCK' } },
      });
      if (!existing) break;
      slug = `${toSlug(command.title)}-${i}`;
    }
    const authorId = command.requesterId ?? (await this.prisma.user.findFirst())?.id;
    if (!authorId) throw new Error('No author');

    const post = await this.prisma.post.create({
      data: {
        authorId,
        title: command.title,
        slug,
        status: status as any,
        type: 'WP_BLOCK' as any,
        format: 'STANDARD' as any,
        commentStatus: 'OPEN' as any,
        pingStatus: 'OPEN' as any,
        password: command.password ?? null,
        content: command.content ?? '',
        publishedAt: command.date
          ? new Date(command.date.endsWith('Z') || /[+-]\d{2}:\d{2}$/.test(command.date) ? command.date : command.date + 'Z')
          : null,
      },
    });

    if (command.meta && Object.keys(command.meta).length > 0) {
      for (const [metaKey, metaValue] of Object.entries(command.meta)) {
        await this.prisma.postMeta.upsert({
          where: { postId_metaKey: { postId: post.id, metaKey } },
          create: { postId: post.id, metaKey, metaValue },
          update: { metaValue },
        });
      }
    }

    return {
      id: post.id,
      statusCode: 201,
      location: `/api/blocks/${post.id}`,
    };
  }
}
