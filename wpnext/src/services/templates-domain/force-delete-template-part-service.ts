import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteTemplatePartCommand {
  templatePartId?: string | null;
}

export class ForceDeleteTemplatePartService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteTemplatePartCommand): Promise<void> {
    const templatePartId = command.templatePartId;
    if (!templatePartId) throw new Error('template part not found');

    const part = await this.prisma.post.findFirst({
      where: { id: templatePartId, type: 'WP_TEMPLATE_PART' },
    });
    if (!part) throw new Error('template part not found');

    try {
      await this.prisma.post.delete({
        where: { id: templatePartId },
      });
    } catch (e) {
      if (e && typeof e === 'object' && 'code' in e && (e as { code: string }).code === 'P2025') {
        throw new Error('template part not found');
      }
      throw e;
    }
  }
}
