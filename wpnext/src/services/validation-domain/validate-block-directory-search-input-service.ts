import { PrismaClient } from '@generated/prisma';

export interface ValidateBlockDirectorySearchInputCommand {
  term?: string;
  page?: number;
  per_page?: number;
  [key: string]: unknown;
}

export class ValidateBlockDirectorySearchInputService {
  constructor(private readonly _prisma: PrismaClient) {}

  async execute(cmd: ValidateBlockDirectorySearchInputCommand): Promise<void> {
    const term = cmd.term;
    if (term == null || (typeof term === 'string' && term.trim() === '')) {
      throw new Error('term parameter is required');
    }

    const page = cmd.page;
    if (page != null) {
      const p = typeof page === 'string' ? parseInt(page, 10) : Number(page);
      if (isNaN(p) || p <= 0) {
        throw new Error('page must be a positive integer');
      }
    }

    const perPage = cmd.per_page;
    if (perPage != null) {
      const pp = typeof perPage === 'string' ? parseInt(perPage, 10) : Number(perPage);
      if (isNaN(pp) || pp <= 0 || pp > 100) {
        throw new Error('per_page must be between 1 and 100');
      }
    }
  }
}
