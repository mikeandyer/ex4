import { PrismaClient } from '@generated/prisma';

export interface ResolveNavigationListVisibilityCommand {
  requesterId?: string | null;
  requesterRole?: string | null;
  context?: string;
  requestedStatus?: string;
}

export interface ResolveNavigationListVisibilityResult {
  visibleStatuses: string[];
}

export class ResolveNavigationListVisibilityService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ResolveNavigationListVisibilityCommand): Promise<ResolveNavigationListVisibilityResult> {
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
      if (requesterRole === 'AUTHOR') {
        throw new Error('authentication required');
      }
    }

    if (requesterId == null || requesterId === '' || requesterRole == null || requesterRole === '' || requesterRole === '匿名') {
      return { visibleStatuses: ['publish'] };
    }

    return {
      visibleStatuses: ['publish', 'draft', 'private', 'trash'],
    };
  }
}
