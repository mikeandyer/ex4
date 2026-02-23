import { PrismaClient } from '@generated/prisma';

export interface CheckDotorgCommunicationTestPermissionsCommand {
  requesterId?: string | null;
  requesterRole?: string;
}

export class CheckDotorgCommunicationTestPermissionsService {
  constructor(private readonly _prisma: PrismaClient) {}

  async execute(cmd: CheckDotorgCommunicationTestPermissionsCommand): Promise<void> {
    const { requesterId, requesterRole } = cmd;
    if (requesterId == null || requesterId === '') {
      throw new Error('authentication required');
    }
    if (requesterRole !== 'ADMINISTRATOR') {
      throw new Error('permission denied');
    }
  }
}
