import { PrismaClient } from '@generated/prisma';

export interface BuildPaginatedResponseCommand {
  postIds?: string[];
  page?: number;
  perPage?: number;
  orderby?: string;
  order?: string;
  context?: string;
  search?: string;
}

export interface BuildPaginatedResponseResult {
  items: unknown[];
  total: number;
  totalPages: number;
  page: number;
  perPage: number;
  orderby: string;
  order: string;
}

export class BuildPaginatedResponseService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: BuildPaginatedResponseCommand): Promise<BuildPaginatedResponseResult> {
    throw new Error('Not yet implemented');
  }
}
