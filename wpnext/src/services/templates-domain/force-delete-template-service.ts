import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteTemplateCommand {
  templateId?: string | null;
}

export class ForceDeleteTemplateService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteTemplateCommand): Promise<void> {
    const templateId = command.templateId;
    if (!templateId) throw new Error('template not found');

    const template = await this.prisma.post.findFirst({
      where: { id: templateId, type: 'WP_TEMPLATE' },
    });
    if (!template) throw new Error('template not found');

    try {
      await this.prisma.post.delete({
        where: { id: templateId },
      });
    } catch (e) {
      if (e && typeof e === 'object' && 'code' in e && (e as { code: string }).code === 'P2025') {
        throw new Error('template not found');
      }
      throw e;
    }
  }
}
