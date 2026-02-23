import { PrismaClient } from '@generated/prisma';
import { Prisma } from '@generated/prisma/client';

export interface ApplyCategoryQueryFiltersCommand {
  search?: string;
  parent?: string | number;
  hide_empty?: boolean;
  include?: string[];
  exclude?: string[];
  slug?: string;
  post?: string;
}

export interface ApplyCategoryQueryFiltersResult {
  items: { id: string }[];
}

export class ApplyCategoryQueryFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplyCategoryQueryFiltersCommand): Promise<ApplyCategoryQueryFiltersResult> {
    const where: Prisma.TermWhereInput = { taxonomy: 'CATEGORY' };

    if (command.search) {
      where.name = { contains: command.search, mode: 'insensitive' };
    }

    if (command.parent !== undefined) {
      if (command.parent === 0 || command.parent === '0') {
        where.parentId = null;
      } else {
        const parentId = typeof command.parent === 'string' ? command.parent : String(command.parent);
        where.parentId = parentId;
      }
    }

    if (command.hide_empty === true) {
      where.count = { gt: 0 };
    }

    if (command.include?.length) {
      where.id = { in: command.include };
    }

    if (command.exclude?.length) {
      where.id = { notIn: command.exclude };
    }

    if (command.slug) {
      where.slug = command.slug;
    }

    if (command.post) {
      const postId = command.post;
      where.termRelationships = {
        some: { postId },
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
