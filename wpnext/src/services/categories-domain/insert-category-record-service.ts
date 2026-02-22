import { PrismaClient } from '@generated/prisma';

export interface InsertCategoryRecordCommand {
  name: string;
  slug?: string;
  description?: string;
  parent?: string | null;
  meta?: Record<string, string>;
}

export interface InsertCategoryRecordResult {
  id: string;
  statusCode: number;
  location: string;
}

function toSlug(s: string): string {
  return s.toLowerCase().replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '') || 'uncategorized';
}

export class InsertCategoryRecordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: InsertCategoryRecordCommand): Promise<InsertCategoryRecordResult> {
    if (!command.name || command.name.trim() === '') {
      throw new Error('name is required');
    }
    let slug = command.slug ?? toSlug(command.name);
    for (let i = 2; ; i++) {
      const existing = await this.prisma.term.findUnique({
        where: { slug_taxonomy: { slug, taxonomy: 'CATEGORY' } },
      });
      if (!existing) break;
      slug = `${toSlug(command.name)}-${i}`;
    }

    const term = await this.prisma.term.create({
      data: {
        name: command.name,
        slug,
        taxonomy: 'CATEGORY',
        description: command.description ?? null,
        parentId: command.parent && command.parent !== '0' ? command.parent : null,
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
      location: `/api/categories/${term.id}`,
    };
  }
}
