import { PrismaClient } from '@generated/prisma';

export interface GetSidebarCommand {
  sidebarId?: string;
  context?: string;
}

export class GetSidebarService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: GetSidebarCommand): Promise<unknown> {
    const c = cmd as Record<string, unknown>;
    const sidebarId =
      cmd.sidebarId ?? c['sidebar_id'] ?? c['sidebarId'] ?? (c['context'] as string);
    if (!sidebarId) throw new Error('sidebar not found');
    const sidebar = await this.prisma.sidebar.findUnique({
      where: { id: String(sidebarId) },
      include: { widgets: { orderBy: { sortOrder: 'asc' } } },
    });
    if (!sidebar) throw new Error('sidebar not found');
    return {
      id: sidebar.id,
      name: sidebar.name,
      description: sidebar.description,
      class: sidebar.class,
      status: sidebar.status,
      widgets: sidebar.widgets.map((w) => ({
        id: w.id,
        id_base: w.idBase,
        sidebar_id: w.sidebarId,
        sort_order: w.sortOrder,
      })),
    };
  }
}
