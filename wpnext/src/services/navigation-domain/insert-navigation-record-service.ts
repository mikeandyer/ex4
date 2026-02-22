import { PrismaClient } from '@generated/prisma';

export interface InsertNavigationRecordCommand {
  title: string;
  slug?: string;
  content?: string;
  status?: string;
}

export interface InsertNavigationRecordResult {
  id: string;
  statusCode: number;
  location: string;
}

const STATUS_MAP: Record<string, string> = {
  draft: 'DRAFT', publish: 'PUBLISH', future: 'FUTURE',
  pending: 'PENDING', private: 'PRIVATE', trash: 'TRASH',
};

function toSlug(s: string): string {
  return s.toLowerCase().replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '') || 'navigation';
}

export class InsertNavigationRecordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: InsertNavigationRecordCommand): Promise<InsertNavigationRecordResult> {
    if (!command.title || command.title.trim() === '') {
      throw new Error('title is required');
    }
    const status = STATUS_MAP[command.status ?? 'draft'] ?? 'DRAFT';
    const authorId = (await this.prisma.user.findFirst())?.id;
    if (!authorId) throw new Error('No author');

    let slug = command.slug ?? toSlug(command.title);
    for (let i = 2; ; i++) {
      const existing = await this.prisma.post.findUnique({
        where: { slug_type: { slug, type: 'WP_NAVIGATION' } },
      });
      if (!existing) break;
      slug = `${toSlug(command.title)}-${i}`;
    }

    const post = await this.prisma.post.create({
      data: {
        authorId,
        title: command.title,
        slug,
        status: status as any,
        type: 'WP_NAVIGATION' as any,
        format: 'STANDARD' as any,
        commentStatus: 'OPEN' as any,
        pingStatus: 'OPEN' as any,
        content: command.content ?? '',
      },
    });

    return {
      id: post.id,
      statusCode: 201,
      location: `/api/navigations/${post.id}`,
    };
  }
}
