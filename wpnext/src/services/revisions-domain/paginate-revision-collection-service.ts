import { PrismaClient } from '@generated/prisma';

export interface PaginateRevisionCollectionCommand {
  revisionIds?: string[];
  perPage?: number;
  page?: number;
  offset?: number;
  orderby?: string;
  order?: string;
  context?: string;
}

export interface PaginateRevisionCollectionResult {
  revisions?: Array<Record<string, unknown>>;
  total?: number;
}

export class PaginateRevisionCollectionService {
  constructor(private readonly _prisma: PrismaClient) {}

  async execute(cmd: PaginateRevisionCollectionCommand): Promise<PaginateRevisionCollectionResult> {
    const ids = cmd.revisionIds ?? [];
    const perPage = cmd.perPage ?? 10;
    const page = cmd.page ?? 1;
    const offset = cmd.offset ?? (page - 1) * perPage;

    if (ids.length === 0) {
      return { revisions: [], total: 0 };
    }

    const slice = ids.slice(offset, offset + perPage);
    const revisions = await this._prisma.post.findMany({
      where: { id: { in: slice }, type: 'REVISION' as any },
    });
    return {
      revisions: revisions.map((r: { id: string; title: string }) => ({ id: r.id, title: r.title })),
      total: ids.length,
    };
  }
}
