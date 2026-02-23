import { PrismaClient } from '@generated/prisma';
import { Prisma } from '@generated/prisma/client';

export interface BuildPaginatedNavMenuResponseCommand {
  items?: { id: string }[];
  page?: number;
  per_page?: number;
  orderby?: string;
  order?: string;
  include?: string[];
}

export interface BuildPaginatedNavMenuResponseResult {
  items: unknown[];
  total: number;
  totalPages: number;
  page: number;
  orderby?: string;
  order?: string;
}

export class BuildPaginatedNavMenuResponseService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: BuildPaginatedNavMenuResponseCommand): Promise<BuildPaginatedNavMenuResponseResult> {
    const { items: inputItems, page = 1, per_page = 10, orderby = 'name', order = 'asc', include } = command;

    if (per_page > 100) {
      throw new Error('per_page must not exceed 100');
    }

    let items: { id: string; name?: string; slug?: string }[] = [];

    if (inputItems?.length) {
      items = inputItems;
    } else {
      const where: Prisma.TermWhereInput = { taxonomy: 'NAV_MENU' };
      if (include?.length) {
        where.id = { in: include };
      }
      const terms = await this.prisma.term.findMany({
        where,
        select: { id: true, name: true, slug: true },
        orderBy: orderby === 'include' && include?.length ? { id: 'asc' } : { [orderby === 'name' ? 'name' : 'id']: order as 'asc' | 'desc' },
      });

      if (orderby === 'include' && include?.length) {
        const orderMap = new Map(include.map((id, i) => [id, i]));
        terms.sort((a, b) => (orderMap.get(a.id) ?? 999) - (orderMap.get(b.id) ?? 999));
      }
      items = terms;
    }

    const total = items.length;
    const totalPages = total === 0 ? 0 : Math.ceil(total / per_page);
    const start = (page - 1) * per_page;
    const pageItems = items.slice(start, start + per_page);

    return {
      items: pageItems,
      total,
      totalPages,
      page,
      orderby,
      order,
    };
  }
}
