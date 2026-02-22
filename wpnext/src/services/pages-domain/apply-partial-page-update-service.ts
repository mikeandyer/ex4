import { PrismaClient } from '@generated/prisma';

export interface ApplyPartialPageUpdateCommand {
  pageId: string;
  [key: string]: unknown;
}

export class ApplyPartialPageUpdateService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ApplyPartialPageUpdateCommand): Promise<void> {
    throw new Error('Not yet implemented');
  }
}
