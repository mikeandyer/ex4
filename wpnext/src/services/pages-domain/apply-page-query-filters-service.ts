import { PrismaClient } from '@generated/prisma';

export interface ApplyPageQueryFiltersCommand {
  author?: string;
  authorExclude?: string;
  after?: string;
  search?: string;
  searchColumns?: string[];
  include?: string[];
  slug?: string;
  parent?: string;
  parentExclude?: string[];
}

export interface ApplyPageQueryFiltersResult {
  items: unknown[];
}

export class ApplyPageQueryFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ApplyPageQueryFiltersCommand): Promise<ApplyPageQueryFiltersResult> {
    throw new Error('Not yet implemented');
  }
}
