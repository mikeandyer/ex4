import { PrismaClient } from '@generated/prisma';

export interface CheckSiteHealthPermissionsCommand {
  requesterId?: string | null;
  requesterRole?: string;
}

export class CheckSiteHealthPermissionsService {
  constructor(private readonly _prisma: PrismaClient) {}

  async execute(cmd: CheckSiteHealthPermissionsCommand): Promise<void> {
    const { requesterId, requesterRole } = cmd;
    if (requesterId == null || requesterId === '') {
      throw new Error('authentication required');
    }
    if (requesterRole !== 'ADMINISTRATOR') {
      throw new Error('permission denied');
    }
  }
}
