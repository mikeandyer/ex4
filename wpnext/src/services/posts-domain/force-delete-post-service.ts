import { PrismaClient } from '@generated/prisma';

export interface ForceDeletePostCommand {
  postId: string;
  requesterId: string | null;
  requesterRole: string;
}

export class ForceDeletePostService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ForceDeletePostCommand): Promise<void> {
    throw new Error('Not yet implemented');
  }
}
