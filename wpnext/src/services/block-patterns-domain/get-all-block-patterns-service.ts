import { PrismaClient } from '@generated/prisma';

export interface GetAllBlockPatternsCommand {
  [key: string]: unknown;
}

export interface GetAllBlockPatternsResult {
  blockPatterns?: Array<Record<string, unknown>>;
  registry?: string[];
}

export class GetAllBlockPatternsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_cmd: GetAllBlockPatternsCommand): Promise<GetAllBlockPatternsResult> {
    const patterns = await this.prisma.blockPattern.findMany({
      orderBy: { name: 'asc' },
    });
    const registry = patterns.map((p: { name: string }) => p.name);
    return {
      blockPatterns: patterns.map((p: { id: string; name: string; title: string; description: string | null; categories: unknown }) => ({
        id: p.id,
        name: p.name,
        title: p.title,
        description: p.description,
        categories: p.categories,
      })),
      registry,
    };
  }
}
