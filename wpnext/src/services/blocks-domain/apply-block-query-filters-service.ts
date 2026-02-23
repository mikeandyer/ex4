import { PrismaClient } from '@generated/prisma';
import { Prisma } from '@generated/prisma/client';

export interface ApplyBlockQueryFiltersCommand {
  visibleStatuses: string[];
  status?: string;
  search?: string;
}

export interface ApplyBlockQueryFiltersResult {
  items: { id: string }[];
}

const STATUS_MAP: Record<string, string> = {
  publish: 'PUBLISH',
  draft: 'DRAFT',
  pending: 'PENDING',
  private: 'PRIVATE',
  trash: 'TRASH',
};

export class ApplyBlockQueryFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplyBlockQueryFiltersCommand): Promise<ApplyBlockQueryFiltersResult> {
    const { visibleStatuses, status, search } = command;

    if (!visibleStatuses || visibleStatuses.length === 0) {
      throw new Error('visibleStatuses is required');
    }

    const statusValues = visibleStatuses
      .map((s) => STATUS_MAP[s] ?? s)
      .filter(Boolean);

    const where: Prisma.PostWhereInput = {
      type: 'WP_BLOCK',
      status: { in: statusValues as any },
    };

    if (status) {
      const s = STATUS_MAP[status] ?? status;
      where.status = s as any;
    }

    if (search) {
      where.OR = [
        { title: { contains: search, mode: 'insensitive' } },
        { content: { contains: search, mode: 'insensitive' } },
      ];
    }

    const items = await this.prisma.post.findMany({
      where,
      select: { id: true },
      orderBy: { updatedAt: 'desc' },
    });

    return { items };
  }
}
