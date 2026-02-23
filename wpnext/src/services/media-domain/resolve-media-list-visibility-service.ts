import { PrismaClient } from '@generated/prisma';

export interface ResolveMediaListVisibilityCommand {
  requesterId?: string | null;
  requesterRole?: string | null;
  context?: string;
  requestedStatus?: string;
}

export interface ResolveMediaListVisibilityResult {
  visibleStatuses: string[];
  restrictToAuthorId?: string;
}

export class ResolveMediaListVisibilityService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ResolveMediaListVisibilityCommand): Promise<ResolveMediaListVisibilityResult> {
    const { requesterId, requesterRole, context = 'view', requestedStatus } = command;

    if (context === 'edit') {
      if (requesterId == null || requesterId === '' || requesterRole == null || requesterRole === '') {
        throw new Error('authentication required');
      }
    }

    if (requestedStatus === 'trash') {
      if (requesterId == null || requesterId === '' || requesterRole == null || requesterRole === '') {
        throw new Error('authentication required');
      }
    }

    if (requesterId == null || requesterId === '' || requesterRole == null || requesterRole === '') {
      return { visibleStatuses: ['inherit'] };
    }

    if (requesterRole === 'EDITOR' || requesterRole === 'ADMINISTRATOR') {
      return {
        visibleStatuses: ['inherit', 'publish', 'draft', 'pending', 'future', 'trash', 'private'],
      };
    }

    if (requesterRole === 'AUTHOR' || requesterRole === 'CONTRIBUTOR') {
      if (context === 'edit' || requestedStatus === 'trash') {
        return {
          visibleStatuses: requestedStatus === 'trash' ? ['trash'] : ['inherit', 'publish', 'draft', 'pending', 'future', 'trash', 'private'],
          restrictToAuthorId: requesterId,
        };
      }
      return {
        visibleStatuses: ['inherit'],
      };
    }

    return { visibleStatuses: ['inherit'] };
  }
}
