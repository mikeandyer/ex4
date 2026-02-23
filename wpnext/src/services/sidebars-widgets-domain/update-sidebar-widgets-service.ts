import { PrismaClient } from '@generated/prisma';

export interface UpdateSidebarWidgetsCommand {
  sidebarId?: string;
  sidebar?: string;
  widgets?: string[];
}

export class UpdateSidebarWidgetsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: UpdateSidebarWidgetsCommand): Promise<unknown> {
    const sidebarId = String(cmd.sidebarId ?? cmd.sidebar ?? '');
    if (!sidebarId) throw new Error('sidebar not found');
    const widgets = (cmd.widgets ?? []) as string[];

    try {
      const sidebar = await this.prisma.sidebar.findUnique({
        where: { id: sidebarId },
      });
      if (!sidebar) throw new Error('sidebar not found');

      await this.prisma.widget.deleteMany({ where: { sidebarId } });

      for (let i = 0; i < widgets.length; i++) {
        const widgetId = widgets[i];
        const idBase = widgetId.replace(/-\d+$/, '');
        await this.prisma.widget.create({
          data: {
            id: widgetId,
            idBase: idBase,
            sidebarId,
            sortOrder: i,
          },
        });
      }

      const updated = await this.prisma.sidebar.findUnique({
        where: { id: sidebarId },
        include: { widgets: { orderBy: { sortOrder: 'asc' } } },
      });
      return {
        id: updated!.id,
        widgets: updated!.widgets.map((w) => ({
          id: w.id,
          id_base: w.idBase,
          sidebar_id: w.sidebarId,
          sort_order: w.sortOrder,
        })),
      };
    } catch (e) {
      if (e && typeof e === 'object' && 'code' in e && (e as { code: string }).code === 'P2025') {
        throw new Error('sidebar not found');
      }
      throw e;
    }
  }
}
