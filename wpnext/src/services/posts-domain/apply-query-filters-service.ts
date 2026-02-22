import { PrismaClient } from '@generated/prisma';

export interface ApplyQueryFiltersCommand {
  author?: string;
  authorExclude?: string;
  categories?: string[];
  search?: string;
  slug?: string;
  sticky?: boolean;
  visibleStatuses: string[];
}

export interface ApplyQueryFiltersResult {
  items: unknown[];
}

export class ApplyQueryFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ApplyQueryFiltersCommand): Promise<ApplyQueryFiltersResult> {
    throw new Error('Not yet implemented');
  }
}
