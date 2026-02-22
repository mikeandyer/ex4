import { PrismaClient } from '@generated/prisma';

export interface TrashPostCommand {
  postId: string;
  requesterId: string | null;
  requesterRole: string;
}

export class TrashPostService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: TrashPostCommand): Promise<void> {
    throw new Error('Not yet implemented');
  }
}
