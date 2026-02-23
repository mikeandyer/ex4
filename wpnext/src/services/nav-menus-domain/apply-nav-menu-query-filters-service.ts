import { PrismaClient } from '@generated/prisma';
import { Prisma } from '@generated/prisma/client';

export interface ApplyNavMenuQueryFiltersCommand {
  search?: string;
  include?: string[];
  exclude?: string[];
  slug?: string;
}

export interface ApplyNavMenuQueryFiltersResult {
  items: { id: string }[];
}

export class ApplyNavMenuQueryFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplyNavMenuQueryFiltersCommand): Promise<ApplyNavMenuQueryFiltersResult> {
    const { search, include, exclude, slug } = command;

    const where: Prisma.TermWhereInput = { taxonomy: 'NAV_MENU' };

    if (search) {
      where.name = { contains: search, mode: 'insensitive' };
    }

    if (include?.length) {
      where.id = { in: include };
    }

    if (exclude?.length) {
      where.id = { notIn: exclude };
    }

    if (slug) {
      where.slug = slug;
    }

    const items = await this.prisma.term.findMany({
      where,
      select: { id: true },
      orderBy: { name: 'asc' },
    });

    return { items };
  }
}
