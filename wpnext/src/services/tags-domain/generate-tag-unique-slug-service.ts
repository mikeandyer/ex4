import { PrismaClient } from '@generated/prisma';

export interface GenerateTagUniqueSlugCommand {
  tagId?: string;
  name?: string;
  slug?: string;
}

function toSlug(s: string): string {
  return s
    .toLowerCase()
    .replace(/[^a-z0-9\s-]/g, '')
    .replace(/\s+/g, '-')
    .replace(/-+/g, '-')
    .replace(/^-|-$/g, '');
}

export class GenerateTagUniqueSlugService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: GenerateTagUniqueSlugCommand): Promise<void> {
    const tagId = command.tagId as string;
    if (!tagId) throw new Error('tag not found');

    const tag = await this.prisma.term.findFirst({
      where: { id: tagId, taxonomy: 'TAG' },
    });
    if (!tag) throw new Error('tag not found');

    let baseSlug: string;
    if (command.slug) {
      baseSlug = String(command.slug);
    } else if (command.name && String(command.name).trim().length > 0) {
      baseSlug = toSlug(String(command.name));
    } else {
      baseSlug = toSlug(tag.name);
    }

    let slug = baseSlug;
    const existing = await this.prisma.term.findFirst({
      where: {
        slug,
        taxonomy: 'TAG',
        id: { not: tagId },
      },
    });
    if (existing) slug = `${baseSlug}-2`;

    await this.prisma.term.update({
      where: { id: tagId },
      data: { slug },
    });
  }
}
