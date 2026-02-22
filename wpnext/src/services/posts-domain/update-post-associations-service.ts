import { PrismaClient } from '@generated/prisma';

export interface UpdatePostAssociationsCommand {
  postId: string;
  format?: string;
  featuredMedia?: string | number;
  categories?: string[];
  tags?: string[];
  sticky?: boolean;
  [key: string]: unknown;
}

export class UpdatePostAssociationsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: UpdatePostAssociationsCommand): Promise<void> {
    throw new Error('Not yet implemented');
  }
}
