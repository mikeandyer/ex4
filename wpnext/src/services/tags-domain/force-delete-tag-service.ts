import { PrismaClient } from '@generated/prisma';

export interface ForceDeleteTagCommand {
  tagId?: string;
}

export interface ForceDeleteTagResult {
  deleted: boolean;
  previous: { name: string; slug: string; description?: string };
}

export class ForceDeleteTagService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ForceDeleteTagCommand): Promise<ForceDeleteTagResult> {
    const tagId = command.tagId;
    if (!tagId) throw new Error('tag not found');

    const tag = await this.prisma.term.findFirst({
      where: { id: tagId, taxonomy: 'TAG' },
    });
    if (!tag) throw new Error('tag not found');

    const previous = { name: tag.name, slug: tag.slug, description: tag.description ?? undefined };

    await this.prisma.term.delete({ where: { id: tagId } });

    return { deleted: true, previous };
  }
}
