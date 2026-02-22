import { PrismaClient } from '@generated/prisma';

export interface ResolveListVisibilityCommand {
  requesterId: string | null;
  requesterRole: string | null;
  context?: string;
  requestedStatus?: string;
}

export interface ResolveListVisibilityResult {
  visibleStatuses: string[];
}

export class ResolveListVisibilityService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ResolveListVisibilityCommand): Promise<ResolveListVisibilityResult> {
    throw new Error('Not yet implemented');
  }
}
