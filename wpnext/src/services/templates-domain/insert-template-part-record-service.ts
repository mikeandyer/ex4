import { PrismaClient } from '@generated/prisma';

export interface InsertTemplatePartRecordCommand {
  title: string;
  slug?: string;
  content?: string;
  area?: string;
}

export interface InsertTemplatePartRecordResult {
  id: string;
  statusCode: number;
  location: string;
}

function toSlug(s: string): string {
  return s.toLowerCase().replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '') || 'template-part';
}

export class InsertTemplatePartRecordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: InsertTemplatePartRecordCommand): Promise<InsertTemplatePartRecordResult> {
    if (!command.title || command.title.trim() === '') {
      throw new Error('title is required');
    }
    const authorId = (await this.prisma.user.findFirst())?.id;
    if (!authorId) throw new Error('No author');

    let slug = command.slug ?? toSlug(command.title);
    for (let i = 2; ; i++) {
      const existing = await this.prisma.post.findUnique({
        where: { slug_type: { slug, type: 'WP_TEMPLATE_PART' } },
      });
      if (!existing) break;
      slug = `${toSlug(command.title)}-${i}`;
    }

    const post = await this.prisma.post.create({
      data: {
        authorId,
        title: command.title,
        slug,
        status: 'PUBLISH' as any,
        type: 'WP_TEMPLATE_PART' as any,
        format: 'STANDARD' as any,
        commentStatus: 'OPEN' as any,
        pingStatus: 'OPEN' as any,
        content: command.content ?? '',
      },
    });

    return {
      id: post.id,
      statusCode: 201,
      location: `/api/template-parts/${post.id}`,
    };
  }
}
