import { PrismaClient } from '@generated/prisma';

export interface GetAllWidgetsCommand {
  sidebar?: string;
  context?: string;
}

export class GetAllWidgetsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: GetAllWidgetsCommand): Promise<unknown> {
    const sidebarId = cmd.sidebar ?? (cmd as Record<string, unknown>)['sidebar_id'];
    const where = sidebarId ? { sidebarId: String(sidebarId) } : {};
    const widgets = await this.prisma.widget.findMany({
      where,
      orderBy: [{ sidebarId: 'asc' }, { sortOrder: 'asc' }],
    });
    return {
      items: widgets.map((w) => ({
        id: w.id,
        id_base: w.idBase,
        sidebar_id: w.sidebarId,
        sort_order: w.sortOrder,
        instance: w.instance ?? {},
      })),
    };
  }
}
