import { PrismaClient } from '@generated/prisma';

export interface UpdateTemplatePartCommand {
  templatePartId?: string | null;
  title?: string | null;
  content?: string | null;
  area?: string | null;
  status?: string | null;
}

const STATUS_MAP: Record<string, string> = {
  draft: 'DRAFT',
  publish: 'PUBLISH',
  future: 'FUTURE',
  pending: 'PENDING',
  private: 'PRIVATE',
  trash: 'TRASH',
};

export class UpdateTemplatePartService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: UpdateTemplatePartCommand): Promise<{ id: string }> {
    const templatePartId = command.templatePartId;
    if (!templatePartId) throw new Error('template part not found');

    const part = await this.prisma.post.findFirst({
      where: { id: templatePartId, type: 'WP_TEMPLATE_PART' },
    });
    if (!part) throw new Error('template part not found');

    const data: Record<string, unknown> = {};
    if (command.title != null) data.title = command.title;
    if (command.content != null) data.content = command.content;
    if (command.status != null) {
      data.status = (STATUS_MAP[command.status.toLowerCase()] ?? command.status) as any;
    }
    if (Object.keys(data).length > 0) {
      await this.prisma.post.update({
        where: { id: templatePartId },
        data,
      });
    }
    if (command.area != null) {
      await this.prisma.postMeta.upsert({
        where: { postId_metaKey: { postId: templatePartId, metaKey: '_wp_template_part_area' } },
        create: { postId: templatePartId, metaKey: '_wp_template_part_area', metaValue: command.area },
        update: { metaValue: command.area },
      });
    }
    return { id: templatePartId };
  }
}
