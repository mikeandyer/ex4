import { PrismaClient } from '@generated/prisma';

export interface ValidateUpdatePageInputCommand {
  pageId: string;
  [key: string]: unknown;
}

export interface ValidateUpdatePageInputResult {
  valid: boolean;
}

export class ValidateUpdatePageInputService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: ValidateUpdatePageInputCommand): Promise<ValidateUpdatePageInputResult> {
    throw new Error('Not yet implemented');
  }
}
