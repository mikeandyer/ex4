import { PrismaClient } from '@generated/prisma';

export interface GenerateBlockUniqueSlugCommand {
  blockId?: string;
  title?: string;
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

export class GenerateBlockUniqueSlugService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: GenerateBlockUniqueSlugCommand): Promise<void> {
    const blockId = command.blockId as string;
    if (!blockId) throw new Error('block not found');

    const block = await this.prisma.post.findFirst({
      where: { id: blockId, type: 'WP_BLOCK' },
    });
    if (!block) throw new Error('block not found');

    const titleVal = command.title;
    const emptyTitle = titleVal === '' || titleVal === null || titleVal === undefined;
    if (!command.slug && emptyTitle) throw new Error('title is required when slug not provided');

    let baseSlug: string;
    if (command.slug) {
      baseSlug = String(command.slug);
    } else if (titleVal && String(titleVal).trim().length > 0) {
      baseSlug = toSlug(String(titleVal));
    } else {
      baseSlug = toSlug(block.title);
    }

    let slug = baseSlug;
    const existing = await this.prisma.post.findFirst({
      where: {
        slug,
        type: 'WP_BLOCK',
        id: { not: blockId },
      },
    });
    if (existing) slug = `${baseSlug}-2`;

    await this.prisma.post.update({
      where: { id: blockId },
      data: { slug },
    });
  }
}
