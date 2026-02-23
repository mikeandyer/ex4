import { PrismaClient } from '@generated/prisma';

export interface UpdateTemplateCommand {
  templateId?: string | null;
  title?: string | null;
  content?: string | null;
  description?: string | null;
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

export class UpdateTemplateService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: UpdateTemplateCommand): Promise<{ id: string }> {
    const templateId = command.templateId;
    if (!templateId) throw new Error('template not found');

    const template = await this.prisma.post.findFirst({
      where: { id: templateId, type: 'WP_TEMPLATE' },
    });
    if (!template) throw new Error('template not found');

    const data: Record<string, unknown> = {};
    if (command.title != null) data.title = command.title;
    if (command.content != null) data.content = command.content;
    if (command.description != null) data.excerpt = command.description;
    if (command.status != null) {
      data.status = (STATUS_MAP[command.status.toLowerCase()] ?? command.status) as any;
    }
    if (Object.keys(data).length === 0) return { id: templateId };

    await this.prisma.post.update({
      where: { id: templateId },
      data,
    });
    return { id: templateId };
  }
}
