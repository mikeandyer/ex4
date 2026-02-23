import { PrismaClient } from '@generated/prisma';

export interface TrashTemplateCommand {
  templateId?: string | null;
}

export class TrashTemplateService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: TrashTemplateCommand): Promise<{ id: string }> {
    const templateId = command.templateId;
    if (!templateId) throw new Error('template not found');

    const template = await this.prisma.post.findFirst({
      where: { id: templateId, type: 'WP_TEMPLATE' },
    });
    if (!template) throw new Error('template not found');

    await this.prisma.post.update({
      where: { id: templateId },
      data: { status: 'TRASH' as any },
    });
    return { id: templateId };
  }
}
