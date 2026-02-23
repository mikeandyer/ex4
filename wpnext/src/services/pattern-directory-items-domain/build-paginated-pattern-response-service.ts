export interface PaginatePatternCollectionCommand {
  per_page?: number;
  page?: number;
  offset?: number;
  memo?: Map<string, unknown>;
}

export interface PaginatePatternCollectionResult {
  items: unknown[];
  total: number;
  totalPages: number;
  page?: number;
}

export class PaginatePatternCollectionService {
  constructor(_prisma?: unknown) {}

  execute(cmd: PaginatePatternCollectionCommand): PaginatePatternCollectionResult {
    const memo = cmd.memo ?? new Map<string, unknown>();
    const rawPatterns =
      (memo.get('patterns') as unknown[] | undefined) ??
      (memo.get('patternDirectory') as unknown[] | undefined) ??
      [];

    const patterns = Array.isArray(rawPatterns) ? rawPatterns : [];
    const perPage = cmd.per_page ?? 10;
    const page = cmd.page ?? 1;
    const total = patterns.length;
    const totalPages = total === 0 ? 0 : Math.ceil(total / perPage);

    if (cmd.offset !== undefined) {
      const start = Math.max(0, cmd.offset);
      const end = Math.min(start + perPage, total);
      const items = patterns.slice(start, end);
      return { items, total, totalPages, page: 1 };
    }

    if (page < 1 || page > totalPages) {
      return { items: [], total, totalPages, page };
    }

    const start = (page - 1) * perPage;
    const end = Math.min(start + perPage, total);
    const items = patterns.slice(start, end);

    return { items, total, totalPages, page };
  }
}
