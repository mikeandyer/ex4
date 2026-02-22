import { PrismaClient } from '@generated/prisma';

export interface FilterResponseByContextCommand {
  postId: string;
  context: string;
  requesterId?: string | null;
  requesterRole?: string | null;
}

export interface FilterResponseByContextResult {
  [key: string]: unknown;
}

export class FilterResponseByContextService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(_command: FilterResponseByContextCommand): Promise<FilterResponseByContextResult> {
    throw new Error('Not yet implemented');
  }
}
