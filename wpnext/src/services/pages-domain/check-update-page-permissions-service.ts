import { PrismaClient } from '@generated/prisma';

export interface CheckUpdatePagePermissionsCommand {
  pageId: string;
  requesterId: string | null;
  requesterRole: string;
}

export interface CheckUpdatePagePermissionsResult {
  allowed: boolean;
}

export class CheckUpdatePagePermissionsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: CheckUpdatePagePermissionsCommand): Promise<CheckUpdatePagePermissionsResult> {
    throw new Error('Not yet implemented');
  }
}
