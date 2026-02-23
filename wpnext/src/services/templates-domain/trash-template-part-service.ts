import { PrismaClient } from '@generated/prisma';

export interface TrashTemplatePartCommand {
  templatePartId?: string | null;
}

export class TrashTemplatePartService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: TrashTemplatePartCommand): Promise<{ id: string }> {
    const templatePartId = command.templatePartId;
    if (!templatePartId) throw new Error('template part not found');

    const part = await this.prisma.post.findFirst({
      where: { id: templatePartId, type: 'WP_TEMPLATE_PART' },
    });
    if (!part) throw new Error('template part not found');

    await this.prisma.post.update({
      where: { id: templatePartId },
      data: { status: 'TRASH' as any },
    });
    return { id: templatePartId };
  }
}
