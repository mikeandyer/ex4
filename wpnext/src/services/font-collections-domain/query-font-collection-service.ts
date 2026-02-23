import { PrismaClient } from '@generated/prisma';

export interface QueryFontCollectionCommand {
  slug?: string;
  requesterId?: string | null;
  requesterRole?: string;
  context?: string;
}

export class QueryFontCollectionService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryFontCollectionCommand): Promise<unknown> {
    const { slug, requesterId, requesterRole } = cmd;
    if (!requesterId) throw new Error('authentication required');
    if (requesterRole !== 'ADMINISTRATOR') throw new Error('permission denied');
    if (!slug || slug === '') throw new Error('slug required');
    const context = cmd.context;
    if (context && !['view', 'edit', 'embed'].includes(context)) {
      throw new Error('invalid context');
    }
    const option = await this.prisma.option.findUnique({
      where: { optionName: `font_collection_${slug}` },
    });
    if (!option) throw new Error('font collection not found');
    const collection = JSON.parse(option.optionValue ?? '{}');
    return collection;
  }
}
