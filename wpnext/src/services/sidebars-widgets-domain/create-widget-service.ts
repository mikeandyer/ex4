import { PrismaClient } from '@generated/prisma';

export interface CreateWidgetCommand {
  id_base?: string;
  sidebar?: string;
  instance?: Record<string, unknown>;
  title?: string;
  content?: string;
}

async function generateWidgetId(prisma: PrismaClient, idBase: string): Promise<string> {
  const existing = await prisma.widget.findMany({
    where: { idBase },
    select: { id: true },
  });
  const maxNum = existing
    .map((w) => {
      const m = w.id.match(/-(\d+)$/);
      return m ? parseInt(m[1], 10) : 0;
    })
    .reduce((a, b) => Math.max(a, b), 0);
  return `${idBase}-${maxNum + 1}`;
}

export class CreateWidgetService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: CreateWidgetCommand): Promise<unknown> {
    const idBase = String(cmd.id_base ?? '');
    const sidebarId = String(cmd.sidebar ?? '');
    if (!idBase || !sidebarId) throw new Error('invalid input');

    try {
      const sidebar = await this.prisma.sidebar.findUnique({
        where: { id: sidebarId },
      });
      if (!sidebar) throw new Error('sidebar not found');

      const instance: Record<string, unknown> = { ...(cmd.instance as object) };
      if (cmd.title != null) instance.title = cmd.title;
      if (cmd.content != null) instance.content = cmd.content;

      const widgetId = await generateWidgetId(this.prisma, idBase);
      const maxOrder = await this.prisma.widget
        .aggregate({
          where: { sidebarId },
          _max: { sortOrder: true },
        })
        .then((r) => (r._max.sortOrder ?? -1) + 1);

      const widget = await this.prisma.widget.create({
        data: {
          id: widgetId,
          idBase,
          sidebarId,
          sortOrder: maxOrder,
          instance: Object.keys(instance).length > 0 ? instance : {},
        },
      });

      return {
        id: widget.id,
        id_base: widget.idBase,
        sidebar_id: widget.sidebarId,
        sort_order: widget.sortOrder,
        instance: widget.instance ?? {},
      };
    } catch (e) {
      if (e && typeof e === 'object' && 'code' in e && (e as { code: string }).code === 'P2025') {
        throw new Error('sidebar not found');
      }
      throw e;
    }
  }
}
