import { PrismaClient } from '@generated/prisma';

export interface GetAllSidebarsCommand {
  requester_id?: string;
  requester_role?: string;
  context?: string;
}

export class GetAllSidebarsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: GetAllSidebarsCommand): Promise<unknown> {
    const sidebars = await this.prisma.sidebar.findMany({
      include: { widgets: { orderBy: { sortOrder: 'asc' } } },
      orderBy: { id: 'asc' },
    });
    return {
      items: sidebars.map((s) => ({
        id: s.id,
        name: s.name,
        description: s.description,
        class: s.class,
        status: s.status,
        widgets: s.widgets.map((w) => ({
          id: w.id,
          id_base: w.idBase,
          sidebar_id: w.sidebarId,
          sort_order: w.sortOrder,
        })),
      })),
    };
  }
}
