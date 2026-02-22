import { PrismaClient } from '@generated/prisma';

export interface ApplyPartialUpdateCommand {
  postId: string;
  title?: string;
  content?: string;
  excerpt?: string;
  slug?: string;
  status?: string;
  [key: string]: unknown;
}

export class ApplyPartialUpdateService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ApplyPartialUpdateCommand): Promise<void> {
    throw new Error('Not yet implemented');
  }
}
