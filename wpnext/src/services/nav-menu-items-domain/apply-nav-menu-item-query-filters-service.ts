import { PrismaClient } from '@generated/prisma';
import { Prisma } from '@generated/prisma/client';

export interface ApplyNavMenuItemQueryFiltersCommand {
  menus?: string;
  status?: string;
  search?: string;
}

export interface ApplyNavMenuItemQueryFiltersResult {
  items: { id: string }[];
}

const STATUS_MAP: Record<string, string> = {
  publish: 'PUBLISH',
  draft: 'DRAFT',
  pending: 'PENDING',
};

export class ApplyNavMenuItemQueryFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplyNavMenuItemQueryFiltersCommand): Promise<ApplyNavMenuItemQueryFiltersResult> {
    const { menus, status, search } = command;

    const where: Prisma.PostWhereInput = { type: 'NAV_MENU_ITEM' };

    if (menus) {
      where.termRelationships = {
        some: { termId: menus },
      };
    }

    if (status) {
      const s = STATUS_MAP[status] ?? status;
      where.status = s as any;
    }

    if (search) {
      where.title = { contains: search, mode: 'insensitive' };
    }

    const items = await this.prisma.post.findMany({
      where,
      select: { id: true },
      orderBy: { menuOrder: 'asc' },
    });

    return { items };
  }
}
