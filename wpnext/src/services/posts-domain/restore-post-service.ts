import { PrismaClient } from '@generated/prisma';

export interface RestorePostCommand {
  postId: string;
  requesterId: string | null;
  requesterRole: string;
}

export class RestorePostService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: RestorePostCommand): Promise<void> {
    throw new Error('Not yet implemented');
  }
}
