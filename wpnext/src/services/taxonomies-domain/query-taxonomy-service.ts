import { PrismaClient } from '@generated/prisma';

export interface QueryTaxonomyCommand {
  slug: string;
  requesterId?: string | null;
  requesterRole?: string | null;
  context: string;
}

export interface QueryTaxonomyResult {
  allowAccess: boolean;
}

const VALID_CONTEXTS = ['view', 'edit', 'embed'];

export class QueryTaxonomyService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryTaxonomyCommand): Promise<QueryTaxonomyResult> {
    const { slug, requesterId, requesterRole, context } = cmd;

    if (!slug || String(slug).trim() === '') {
      throw new Error('taxonomy not found');
    }

    if (!VALID_CONTEXTS.includes(context)) {
      throw new Error('invalid context');
    }

    const option = await this.prisma.option.findUnique({
      where: { optionName: `registered_taxonomy_${slug}` },
    });

    if (!option || !option.optionValue) {
      throw new Error('taxonomy not found');
    }

    const taxData = JSON.parse(option.optionValue) as Record<string, unknown>;
    const showInRest = taxData['show_in_rest'];
    if (showInRest === false) {
      throw new Error('taxonomy not found');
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
