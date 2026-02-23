import { PrismaClient } from '@generated/prisma';

export interface GeneratePageUniqueSlugCommand {
  pageId?: string;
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

export class GeneratePageUniqueSlugService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: GeneratePageUniqueSlugCommand): Promise<void> {
    const pageId = command.pageId as string;
    if (!pageId) throw new Error('page not found');

    const page = await this.prisma.post.findFirst({
      where: { id: pageId, type: 'PAGE' },
    });
    if (!page) throw new Error('page not found');

    let baseSlug: string;
    if (command.slug) {
      baseSlug = command.slug;
    } else if (command.title && String(command.title).trim().length > 0) {
      baseSlug = toSlug(String(command.title));
    } else {
      baseSlug = toSlug(page.title);
    }
    if (!baseSlug) throw new Error('generated slug cannot be empty');

    let slug = baseSlug;
    const existing = await this.prisma.post.findFirst({
      where: {
        slug,
        type: 'PAGE',
        id: { not: pageId },
      },
    });
    if (existing) slug = `${baseSlug}-2`;

    await this.prisma.post.update({
      where: { id: pageId },
      data: { slug },
    });
  }
}
