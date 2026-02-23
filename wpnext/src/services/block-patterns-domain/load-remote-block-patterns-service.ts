import { PrismaClient } from '@generated/prisma';

export interface LoadRemoteBlockPatternsCommand {
  [key: string]: unknown;
}

export interface LoadRemoteBlockPatternsResult {
  blockPatterns?: Array<Record<string, unknown>>;
  registry?: string[];
}

export class LoadRemoteBlockPatternsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_cmd: LoadRemoteBlockPatternsCommand): Promise<LoadRemoteBlockPatternsResult> {
    // Minimal: return empty; real impl would fetch from remote
    return { blockPatterns: [], registry: [] };
  }
}
