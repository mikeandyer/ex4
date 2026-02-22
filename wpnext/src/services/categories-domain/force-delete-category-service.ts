import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteCategoryCommand {
  categoryId: string;
}

export class ForceDeleteCategoryService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteCategoryCommand): Promise<void> {
    const existing = await this.prisma.term.findFirst({
      where: { id: command.categoryId, taxonomy: 'CATEGORY' },
    });
    if (!existing) throw new Error('category not found');
    await this.prisma.term.delete({
      where: { id: command.categoryId },
    });
  }
}
