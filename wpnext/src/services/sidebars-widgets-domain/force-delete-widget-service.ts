import { PrismaClient } from '@generated/prisma';
import { checkAdminOnly } from '../permission-helpers/admin-only-permission';

export interface ForceDeleteWidgetCommand {
  widgetId: string;
  requesterId?: string | null;
  requesterRole?: string;
}

export interface ForceDeleteWidgetResult {
  deleted: boolean;
  previous: {
    id: string;
    id_base: string;
    sidebar: string;
    [key: string]: unknown;
  };
}

export class ForceDeleteWidgetService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: ForceDeleteWidgetCommand): Promise<ForceDeleteWidgetResult> {
    checkAdminOnly({ requesterId: cmd.requesterId, requesterRole: cmd.requesterRole });

    const widget = await this.prisma.widget.findUnique({
      where: { id: cmd.widgetId },
    });
    if (!widget) throw new Error('widget not found');

    const previous = {
      id: widget.id,
      id_base: widget.idBase,
      sidebar: widget.sidebarId,
      sort_order: widget.sortOrder,
      instance: widget.instance ?? {},
    };

    await this.prisma.widget.delete({
      where: { id: cmd.widgetId },
    });

    return { deleted: true, previous };
  }
}
