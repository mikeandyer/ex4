import { PrismaClient } from '@generated/prisma';

export interface QueryFontCollectionListCommand {
  requesterId?: string | null;
  requesterRole?: string;
  page?: number;
  per_page?: number;
}

export interface QueryFontCollectionListResult {
  items: unknown[];
  total: number;
  total_pages: number;
  page: number;
  per_page: number;
}

export class QueryFontCollectionListService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryFontCollectionListCommand): Promise<QueryFontCollectionListResult> {
    const { requesterId, requesterRole, page = 1, per_page = 10 } = cmd;
    if (!requesterId) throw new Error('authentication required');
    if (requesterRole !== 'ADMINISTRATOR') throw new Error('permission denied');
    if (page != null && page < 1) throw new Error('page must be positive');
    if (per_page != null && per_page < 1) throw new Error('per_page must be positive');
    const options = await this.prisma.option.findMany({
      where: { optionName: { startsWith: 'font_collection_' } },
    });
    const collections = options.map((o) => JSON.parse(o.optionValue ?? '{}'));
    const total = collections.length;
    const totalPages = total === 0 ? 0 : Math.ceil(total / per_page);
    const items = collections.slice((page - 1) * per_page, page * per_page);
    return { items, total, total_pages: totalPages, totalPages, page, per_page };
  }
}
