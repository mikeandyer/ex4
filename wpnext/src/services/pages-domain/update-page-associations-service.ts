import { PrismaClient } from '@generated/prisma';

export interface UpdatePageAssociationsCommand {
  pageId: string;
  featuredMedia?: string;
  meta?: Record<string, string>;
}

export class UpdatePageAssociationsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: UpdatePageAssociationsCommand): Promise<void> {
    throw new Error('Not yet implemented');
  }
}
