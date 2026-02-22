import { PrismaClient } from '@generated/prisma';

export interface ValidateUpdateInputCommand {
  postId: string;
  format?: string;
  categories?: string[];
  tags?: string[];
  [key: string]: unknown;
}

export class ValidateUpdateInputService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ValidateUpdateInputCommand): Promise<void> {
    throw new Error('Not yet implemented');
  }
}
