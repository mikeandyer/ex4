import { PrismaClient } from '@generated/prisma';

export interface ResolvePostAccessCommand {
  postId: string;
  requesterId: string | null;
  requesterRole: string;
}

export interface ResolvePostAccessResult {
  allowAccess: boolean;
}

export class ResolvePostAccessService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ResolvePostAccessCommand): Promise<ResolvePostAccessResult> {
    throw new Error('Not yet implemented');
  }
}
