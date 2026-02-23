import { PrismaClient } from '@generated/prisma';

export interface QueryExternalBlockDirectoryCommand {
  term?: string;
  page?: number;
  per_page?: number;
}

export interface QueryExternalBlockDirectoryResult {
  blockDirectoryItems?: Array<Record<string, unknown>>;
  total?: number;
}

export class QueryExternalBlockDirectoryService {
  constructor(private readonly _prisma: PrismaClient) {}

  async execute(_cmd: QueryExternalBlockDirectoryCommand): Promise<QueryExternalBlockDirectoryResult> {
    return { blockDirectoryItems: [], total: 0 };
  }
}
