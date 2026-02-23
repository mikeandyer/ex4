import { PrismaClient } from '@generated/prisma';

export interface QueryCategoryCommand {
  categoryId: string;
  requesterId?: string | null;
  requesterRole?: string | null;
  context: string;
}

export interface QueryCategoryResult {
  allowAccess: boolean;
}

const VALID_CONTEXTS = ['view', 'edit', 'embed'];

export class QueryCategoryService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryCategoryCommand): Promise<QueryCategoryResult> {
    const { categoryId, requesterId, requesterRole, context } = cmd;

    if (!VALID_CONTEXTS.includes(context)) {
      throw new Error('invalid context');
    }

    const term = await this.prisma.term.findFirst({
      where: { id: categoryId, taxonomy: 'CATEGORY' },
    });

    if (!term) {
      throw new Error('category not found');
    }

    if (context === 'view' || context === 'embed') {
      return { allowAccess: true };
    }

    if (context === 'edit') {
      if (requesterId == null || requesterId === '' || requesterRole == null || requesterRole === '') {
        throw new Error('authentication required');
      }
      if (requesterRole !== 'EDITOR' && requesterRole !== 'ADMINISTRATOR') {
        throw new Error('permission denied');
      }
      return { allowAccess: true };
    }

    return { allowAccess: false };
  }
}
