import { PrismaClient } from '@generated/prisma';
import { Prisma } from '@generated/prisma/client';

export interface ApplyNavigationQueryFiltersCommand {
  search?: string;
  orderby?: string;
  order?: string;
}

export interface ApplyNavigationQueryFiltersResult {
  items: { id: string }[];
}

const ORDER_MAP: Record<string, Prisma.PostOrderByWithRelationInput> = {
  date: { createdAt: 'desc' },
  title: { title: 'asc' },
  id: { id: 'desc' },
  slug: { slug: 'asc' },
  modified: { updatedAt: 'desc' },
};

export class ApplyNavigationQueryFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplyNavigationQueryFiltersCommand): Promise<ApplyNavigationQueryFiltersResult> {
    const { search, orderby = 'date', order = 'desc' } = command;

    const where: Prisma.PostWhereInput = { type: 'WP_NAVIGATION' };

    if (search) {
      where.OR = [
        { title: { contains: search, mode: 'insensitive' } },
        { content: { contains: search, mode: 'insensitive' } },
      ];
    }

    const orderKey = orderby === 'title' ? 'title' : orderby === 'id' ? 'id' : orderby === 'slug' ? 'slug' : orderby === 'modified' ? 'updatedAt' : 'createdAt';
    const orderDir = order === 'asc' ? 'asc' : 'desc';

    const items = await this.prisma.post.findMany({
      where,
      select: { id: true },
      orderBy: { [orderKey]: orderDir },
    });

    return { items };
  }
}
