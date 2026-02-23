import { PrismaClient } from '@generated/prisma';

export interface ResolvePostStatusListVisibilityCommand {
  requesterId?: string | null;
  requesterRole?: string | null;
  context?: string;
}

const ALL_STATUSES = [
  { slug: 'publish', public: true },
  { slug: 'draft', public: false },
  { slug: 'pending', public: false },
  { slug: 'private', public: false },
  { slug: 'future', public: false },
  { slug: 'trash', public: false },
];

const INTERNAL_SLUGS = new Set(['auto-draft', 'inherit']);

export interface ResolvePostStatusListVisibilityResult {
  items: { slug: string }[];
  total: number;
}

export class ResolvePostStatusListVisibilityService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ResolvePostStatusListVisibilityCommand): Promise<ResolvePostStatusListVisibilityResult> {
    const { requesterId, requesterRole, context = 'view' } = command;

    if (context === 'edit') {
      if (requesterId == null || requesterId === '' || requesterRole == null || requesterRole === '' || requesterRole === '匿名') {
        throw new Error('authentication required');
      }
      if (requesterRole === 'SUBSCRIBER') {
        throw new Error('authentication required');
      }
    }

    const isAnonymous = requesterId == null || requesterId === '' || requesterRole == null || requesterRole === '' || requesterRole === '匿名';

    let slugs: string[];
    if (isAnonymous) {
      slugs = ALL_STATUSES.filter((s) => s.public).map((s) => s.slug);
    } else if (requesterRole === 'EDITOR' || requesterRole === 'ADMINISTRATOR') {
      slugs = ALL_STATUSES.map((s) => s.slug);
    } else if (requesterRole === 'AUTHOR') {
      slugs = ['publish', 'draft', 'pending', 'future', 'trash'];
    } else if (requesterRole === 'CONTRIBUTOR') {
      slugs = ['publish', 'draft', 'pending', 'private', 'future', 'trash'];
    } else {
      slugs = ['publish'];
    }

    const items = slugs
      .filter((s) => !INTERNAL_SLUGS.has(s))
      .map((slug) => ({ slug }));

    return { items, total: items.length };
  }
}
