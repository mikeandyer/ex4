import { PrismaClient } from '@generated/prisma';

export interface InsertTagRecordCommand {
  name: string;
  slug?: string;
  description?: string;
  meta?: Record<string, string>;
}

export interface InsertTagRecordResult {
  id: string;
  statusCode: number;
  location: string;
}

function toSlug(s: string): string {
  return s.toLowerCase().replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '') || 'tag';
}

export class InsertTagRecordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: InsertTagRecordCommand): Promise<InsertTagRecordResult> {
    if (!command.name || command.name.trim() === '') {
      throw new Error('name is required');
    }
    let slug = command.slug ?? toSlug(command.name);
    for (let i = 2; ; i++) {
      const existing = await this.prisma.term.findUnique({
        where: { slug_taxonomy: { slug, taxonomy: 'TAG' } },
      });
      if (!existing) break;
      slug = `${toSlug(command.name)}-${i}`;
    }

    const term = await this.prisma.term.create({
      data: {
        name: command.name,
        slug,
        taxonomy: 'TAG',
        description: command.description ?? null,
      },
    });

    if (command.meta && Object.keys(command.meta).length > 0) {
      for (const [metaKey, metaValue] of Object.entries(command.meta)) {
        await this.prisma.termMeta.upsert({
          where: { termId_metaKey: { termId: term.id, metaKey } },
          create: { termId: term.id, metaKey, metaValue },
          update: { metaValue },
        });
      }
    }

    return {
      id: term.id,
      statusCode: 201,
      location: `/api/tags/${term.id}`,
    };
  }
}
