import { PrismaClient } from '@generated/prisma';

export interface CheckPageAutosavePermissionsCommand {
  requesterId: string | null;
  requesterRole: string;
  parentId?: string;
}

export interface CheckPageAutosavePermissionsResult {
  allowed: boolean;
}

export class CheckPageAutosavePermissionsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: CheckPageAutosavePermissionsCommand): Promise<CheckPageAutosavePermissionsResult> {
    throw new Error('Not yet implemented');
  }
}
