import { PrismaClient } from '@generated/prisma';

export interface InsertNavMenuRecordCommand {
  name: string;
  slug?: string;
  description?: string;
  autoAdd?: boolean;
  meta?: Record<string, string>;
}

export interface InsertNavMenuRecordResult {
  id: string;
  statusCode: number;
  location: string;
}

function toSlug(s: string): string {
  return s.toLowerCase().replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '') || 'menu';
}

export class InsertNavMenuRecordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: InsertNavMenuRecordCommand): Promise<InsertNavMenuRecordResult> {
    if (!command.name || command.name.trim() === '') {
      throw new Error('name is required');
    }
    let slug = command.slug ?? toSlug(command.name);
    for (let i = 2; ; i++) {
      const existing = await this.prisma.term.findUnique({
        where: { slug_taxonomy: { slug, taxonomy: 'NAV_MENU' } },
      });
      if (!existing) break;
      slug = `${toSlug(command.name)}-${i}`;
    }

    const term = await this.prisma.term.create({
      data: {
        name: command.name,
        slug,
        taxonomy: 'NAV_MENU',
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
      location: `/api/nav-menus/${term.id}`,
    };
  }
}
