import { PrismaClient } from '@generated/prisma';

export interface ResolvePasswordProtectionCommand {
  postId: string;
  providedPassword?: string | null;
  requesterId?: string;
  requesterRole?: string;
}

export interface ResolvePasswordProtectionResult {
  allowAccess: boolean;
}

export class ResolvePasswordProtectionService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ResolvePasswordProtectionCommand): Promise<ResolvePasswordProtectionResult> {
    throw new Error('Not yet implemented');
  }
}
