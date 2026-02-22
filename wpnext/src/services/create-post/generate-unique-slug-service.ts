import { PrismaClient } from '@generated/prisma';

export interface GenerateUniqueSlugCommand {
  postId: string;
  title?: string;
  slug?: string;
}

export class GenerateUniqueSlugService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: GenerateUniqueSlugCommand): Promise<void> {
    let baseSlug: string;
    if (command.slug) {
      baseSlug = command.slug;
    } else if (command.title && command.title.trim().length > 0) {
      baseSlug = command.title
        .toLowerCase()
        .replace(/[^a-z0-9\s-]/g, '')
        .replace(/\s+/g, '-')
        .replace(/-+/g, '-')
        .replace(/^-|-$/g, '');
    } else {
      baseSlug = command.postId.slice(0, 8).toLowerCase();
    }

    let slug = baseSlug;
    const existing = await this.prisma.post.findFirst({
      where: {
        slug,
        id: { not: command.postId },
      },
    });

    if (existing) {
      slug = `${baseSlug}-2`;
    }

    await this.prisma.post.update({
      where: { id: command.postId },
      data: { slug },
    });
  }
}
