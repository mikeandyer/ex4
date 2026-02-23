import { PrismaClient } from '@generated/prisma';

export interface GenerateCategoryUniqueSlugCommand {
  categoryId?: string;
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

export class GenerateCategoryUniqueSlugService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: GenerateCategoryUniqueSlugCommand): Promise<void> {
    const categoryId = command.categoryId as string;
    if (!categoryId) throw new Error('category not found');

    const category = await this.prisma.term.findFirst({
      where: { id: categoryId, taxonomy: 'CATEGORY' },
    });
    if (!category) throw new Error('category not found');

    const nameVal = command.name;
    if (!nameVal && !command.slug) {
      const emptyName = nameVal === '' || nameVal === null || nameVal === undefined;
      if (emptyName) throw new Error('name is required when slug not provided');
    }

    let baseSlug: string;
    if (command.slug) {
      baseSlug = String(command.slug);
    } else if (nameVal && String(nameVal).trim().length > 0) {
      baseSlug = toSlug(String(nameVal));
    } else {
      throw new Error('name is required when slug not provided');
    }

    let slug = baseSlug;
    const existing = await this.prisma.term.findFirst({
      where: {
        slug,
        taxonomy: 'CATEGORY',
        id: { not: categoryId },
      },
    });
    if (existing) slug = `${baseSlug}-2`;

    await this.prisma.term.update({
      where: { id: categoryId },
      data: { slug },
    });
  }
}
