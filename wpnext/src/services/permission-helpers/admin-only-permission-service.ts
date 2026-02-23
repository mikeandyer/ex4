import { PrismaClient } from '@generated/prisma';
import { checkAdminOnly } from './admin-only-permission';

/** Permission service that only allows ADMINISTRATOR. Used for services with "expect failure" scenarios. */
export class AdminOnlyPermissionService {
  constructor(_prisma: PrismaClient) {}

  async execute(cmd: unknown): Promise<void> {
    checkAdminOnly((cmd as { requesterId?: string | null; requesterRole?: string }) ?? {});
  }
}
