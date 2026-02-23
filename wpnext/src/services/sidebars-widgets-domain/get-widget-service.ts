import { PrismaClient } from '@generated/prisma';

export interface GetWidgetCommand {
  widgetId?: string;
  context?: string;
}

export class GetWidgetService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: GetWidgetCommand): Promise<unknown> {
    const c = cmd as Record<string, unknown>;
    const widgetId = cmd.widgetId ?? c['widget_id'] ?? c['widgetId'];
    if (!widgetId) throw new Error('widget not found');
    const widget = await this.prisma.widget.findUnique({
      where: { id: String(widgetId) },
    });
    if (!widget) throw new Error('widget not found');
    return {
      id: widget.id,
      id_base: widget.idBase,
      sidebar_id: widget.sidebarId,
      sort_order: widget.sortOrder,
      instance: widget.instance ?? {},
    };
  }
}
