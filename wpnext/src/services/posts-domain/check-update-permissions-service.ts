import { PrismaClient } from '@generated/prisma';

export interface CheckUpdatePermissionsCommand {
  postId: string;
  requesterId: string | null;
  requesterRole: string;
  requestedStatus?: string;
  requestedAuthorId?: string;
  requestedSticky?: boolean;
}

export class CheckUpdatePermissionsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: CheckUpdatePermissionsCommand): Promise<void> {
    throw new Error('Not yet implemented');
  }
}
