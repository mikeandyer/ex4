import { PrismaClient } from '@generated/prisma';

export interface ResolveBlockListVisibilityCommand {
  requesterId?: string | null;
  requesterRole?: string | null;
  requestedStatus?: string;
}

export interface ResolveBlockListVisibilityResult {
  visibleStatuses: string[];
}

const EDITOR_PLUS = ['EDITOR', 'ADMINISTRATOR'];

export class ResolveBlockListVisibilityService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: ResolveBlockListVisibilityCommand): Promise<ResolveBlockListVisibilityResult> {
    const { requesterId, requesterRole, requestedStatus } = cmd;

    if (requesterId == null || requesterId === '') {
      throw new Error('authentication required');
    }

    if (requesterRole == null || String(requesterRole).trim() === '') {
      throw new Error('permission denied');
    }

    if (!EDITOR_PLUS.includes(requesterRole)) {
      throw new Error('permission denied');
    }

    const allStatuses = ['publish', 'draft', 'pending', 'future', 'private', 'trash'];

    if (requestedStatus) {
      return {
        visibleStatuses: allStatuses,
      };
    }

    return {
      visibleStatuses: allStatuses,
    };
  }
}
