import { PrismaClient } from '@generated/prisma';

export interface ResolvePagePasswordProtectionCommand {
  pageId: string;
  providedPassword?: string | null;
  requesterId?: string | null;
  requesterRole?: string;
}

export interface ResolvePagePasswordProtectionResult {
  hasAccess: boolean;
}

export class ResolvePagePasswordProtectionService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ResolvePagePasswordProtectionCommand): Promise<ResolvePagePasswordProtectionResult> {
    throw new Error('Not yet implemented');
  }
}
