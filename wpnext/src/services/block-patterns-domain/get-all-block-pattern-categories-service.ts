import { PrismaClient } from '@generated/prisma';

export interface GetAllBlockPatternCategoriesCommand {
  [key: string]: unknown;
}

export interface GetAllBlockPatternCategoriesResult {
  blockPatternCategories?: Array<Record<string, unknown>>;
}

export class GetAllBlockPatternCategoriesService {
  constructor(private readonly _prisma: PrismaClient) {}

  async execute(_cmd: GetAllBlockPatternCategoriesCommand): Promise<GetAllBlockPatternCategoriesResult> {
    const categories = await this._prisma.blockPatternCategory.findMany({
      orderBy: { name: 'asc' },
    });
    return {
      blockPatternCategories: categories.map((c: { id: string; name: string; label: string; description: string | null }) => ({
        id: c.id,
        name: c.name,
        label: c.label,
        description: c.description,
      })),
    };
  }
}
