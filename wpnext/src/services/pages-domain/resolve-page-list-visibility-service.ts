import { PrismaClient } from '@generated/prisma';

export interface ResolvePageListVisibilityCommand {
  requesterId?: string | null;
  requesterRole?: string | null;
  context?: string;
  requestedStatus?: string;
}

export interface ResolvePageListVisibilityResult {
  visibleStatuses: string[];
  restrictToAuthorId?: string;
}

export class ResolvePageListVisibilityService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ResolvePageListVisibilityCommand): Promise<ResolvePageListVisibilityResult> {
    const { requesterId, requesterRole, context, requestedStatus } = command;

    if (context === 'edit') {
      if (requesterId == null || requesterId === '' || requesterRole == null || requesterRole === '' || requesterRole === '匿名') {
        throw new Error('authentication required');
      }
    }

    if (requestedStatus && requestedStatus !== 'publish') {
      if (requesterId == null || requesterId === '' || requesterRole == null || requesterRole === '' || requesterRole === '匿名') {
        throw new Error('authentication required');
      }
    }

    const isAnonymous = requesterId == null || requesterId === '' || requesterRole == null || requesterRole === '' || requesterRole === '匿名';

    if (isAnonymous) {
      return { visibleStatuses: ['publish'] };
    }

    if (requesterRole === 'EDITOR' || requesterRole === 'ADMINISTRATOR') {
      return {
        visibleStatuses: ['publish', 'draft', 'pending', 'future', 'trash', 'private'],
      };
    }

    if (requesterRole === 'AUTHOR') {
      return {
        visibleStatuses: ['publish', 'draft', 'pending'],
        restrictToAuthorId: requesterId,
      };
    }

    return { visibleStatuses: ['publish'] };
  }
}
