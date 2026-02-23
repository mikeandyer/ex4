import { PrismaClient } from '@generated/prisma';

export interface UpdateWidgetCommand {
  widgetId?: string;
  sidebar?: string;
  instance?: Record<string, unknown>;
  title?: string;
  content?: string;
}

export class UpdateWidgetService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: UpdateWidgetCommand): Promise<unknown> {
    const widgetId = String(cmd.widgetId ?? (cmd as Record<string, unknown>)['widget_id'] ?? '');
    if (!widgetId) throw new Error('widget not found');

    try {
      const widget = await this.prisma.widget.findUnique({
        where: { id: widgetId },
      });
      if (!widget) throw new Error('widget not found');

      const updates: Record<string, unknown> = {};
      if (cmd.sidebar != null) updates.sidebarId = cmd.sidebar;
      if (cmd.instance != null) updates.instance = cmd.instance;
      if (cmd.title != null || cmd.content != null) {
        const instance = (widget.instance as Record<string, unknown>) ?? {};
        if (cmd.title != null) (instance as Record<string, unknown>).title = cmd.title;
        if (cmd.content != null) (instance as Record<string, unknown>).content = cmd.content;
        updates.instance = instance;
      }

      if (Object.keys(updates).length > 0) {
        const updated = await this.prisma.widget.update({
          where: { id: widgetId },
          data: updates as Record<string, unknown>,
        });
        return {
          id: updated.id,
          id_base: updated.idBase,
          sidebar_id: updated.sidebarId,
          sort_order: updated.sortOrder,
          instance: updated.instance ?? {},
        };
      }

      return {
        id: widget.id,
        id_base: widget.idBase,
        sidebar_id: widget.sidebarId,
        sort_order: widget.sortOrder,
        instance: widget.instance ?? {},
      };
    } catch (e) {
      if (e && typeof e === 'object' && 'code' in e && (e as { code: string }).code === 'P2025') {
        throw new Error('widget not found');
      }
      throw e;
    }
  }
}
