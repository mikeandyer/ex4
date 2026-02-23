import { PrismaClient } from '@generated/prisma';
import { Prisma } from '@generated/prisma/client';

export interface ApplyTagQueryFiltersCommand {
  search?: string;
  include?: string[];
  exclude?: string[];
  slug?: string;
  hide_empty?: boolean;
  post?: string;
}

export interface ApplyTagQueryFiltersResult {
  items: { id: string }[];
}

export class ApplyTagQueryFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplyTagQueryFiltersCommand): Promise<ApplyTagQueryFiltersResult> {
    const { search, include, exclude, slug, hide_empty, post } = command;

    const where: Prisma.TermWhereInput = { taxonomy: 'TAG' };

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

    if (hide_empty === true) {
      where.count = { gt: 0 };
    }

    if (post) {
      where.termRelationships = {
        some: { postId: post },
      };
    }

    const items = await this.prisma.term.findMany({
      where,
      select: { id: true },
      orderBy: { name: 'asc' },
    });

    return { items };
  }
}
