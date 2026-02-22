import { PrismaClient } from '@generated/prisma';

export interface CheckCreatePagePermissionsCommand {
  requesterId: string | null;
  requesterRole: string;
}

export interface CheckCreatePagePermissionsResult {
  allowed: boolean;
}

export class CheckCreatePagePermissionsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: CheckCreatePagePermissionsCommand): Promise<CheckCreatePagePermissionsResult> {
    throw new Error('Not yet implemented');
  }
}
