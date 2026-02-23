import { PrismaClient } from '@generated/prisma';

const VALID_TYPES = new Set(['post', 'attachment', 'term']);
const VALID_SUBTYPES: Record<string, Set<string>> = {
  post: new Set(['post', 'page', 'revision']),
  attachment: new Set(['image', 'video', 'audio', 'application']),
  term: new Set(['category', 'post_tag', 'tag']),
};
const VALID_CONTEXTS = new Set(['view', 'embed']);

export interface ValidateSearchInputCommand {
  search?: string;
  type?: string;
  subtype?: string;
  per_page?: number;
  page?: number;
  context?: string;
  [key: string]: unknown;
}

export class ValidateSearchInputService {
  constructor(private readonly _prisma: PrismaClient) {}

  async execute(cmd: ValidateSearchInputCommand): Promise<void> {
    const search = cmd.search;
    if (search == null || (typeof search === 'string' && search.trim() === '')) {
      throw new Error('search parameter is required');
    }

    const type = cmd.type;
    if (type != null && type !== '') {
      if (!VALID_TYPES.has(type.toLowerCase())) {
        throw new Error('invalid type');
      }
    }

    const subtype = cmd.subtype;
    if (subtype != null && subtype !== '' && type) {
      const typeSet = VALID_SUBTYPES[type.toLowerCase()];
      if (typeSet && !typeSet.has(subtype.toLowerCase())) {
        throw new Error('invalid subtype');
      }
    }

    const perPage = cmd.per_page;
    if (perPage != null) {
      const pp = typeof perPage === 'string' ? parseInt(perPage, 10) : Number(perPage);
      if (isNaN(pp) || pp > 100) {
        throw new Error('per_page must not exceed 100');
      }
    }

    const page = cmd.page;
    if (page != null) {
      const p = typeof page === 'string' ? parseInt(page, 10) : Number(page);
      if (isNaN(p) || p <= 0) {
        throw new Error('invalid page');
      }
    }

    const context = cmd.context;
    if (context != null && context !== '') {
      if (!VALID_CONTEXTS.has(context.toLowerCase())) {
        throw new Error('invalid context');
      }
    }
  }
}
