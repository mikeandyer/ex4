import { NextRequest } from 'next/server';
import { verifyToken, isEditorOrAbove, isAuthorOrAbove, isContributorOrAbove, errorJson } from '@/lib/auth';

// ─── WordPress built-in post statuses (code-registered, no DB) ───
// Matches the WordPress REST API reference for /wp/v2/statuses

interface PostStatusData {
  name: string;
  public: boolean;
  queryable: boolean;
  date_floating: boolean;
  private: boolean;
  protected: boolean;
  show_in_list: boolean;
  slug: string;
}

const ALL_STATUSES: Record<string, PostStatusData> = {
  publish: {
    name: 'Published',
    public: true,
    queryable: true,
    date_floating: false,
    private: false,
    protected: false,
    show_in_list: true,
    slug: 'publish',
  },
  draft: {
    name: 'Draft',
    public: false,
    queryable: false,
    date_floating: true,
    private: false,
    protected: false,
    show_in_list: true,
    slug: 'draft',
  },
  pending: {
    name: 'Pending Review',
    public: false,
    queryable: false,
    date_floating: true,
    private: false,
    protected: false,
    show_in_list: true,
    slug: 'pending',
  },
  private: {
    name: 'Private',
    public: false,
    queryable: false,
    date_floating: false,
    private: true,
    protected: false,
    show_in_list: true,
    slug: 'private',
  },
  future: {
    name: 'Scheduled',
    public: false,
    queryable: false,
    date_floating: false,
    private: false,
    protected: false,
    show_in_list: true,
    slug: 'future',
  },
  trash: {
    name: 'Trash',
    public: false,
    queryable: false,
    date_floating: false,
    private: false,
    protected: false,
    show_in_list: false,
    slug: 'trash',
  },
};

// Slugs visible per role (unauthenticated = only public)
// Editor/Administrator: all
// Author: publish, draft, pending, future, trash
// Contributor: publish, draft, pending
// Subscriber: publish only (same as unauthenticated)
const AUTHOR_SLUGS = new Set(['publish', 'draft', 'pending', 'future', 'trash']);
const CONTRIBUTOR_SLUGS = new Set(['publish', 'draft', 'pending']);
const PUBLIC_SLUGS = new Set(['publish']);

function getVisibleSlugs(role: string | null): Set<string> {
  if (!role) return PUBLIC_SLUGS;
  if (isEditorOrAbove(role)) return new Set(Object.keys(ALL_STATUSES));
  if (isAuthorOrAbove(role)) return AUTHOR_SLUGS;
  if (isContributorOrAbove(role)) return CONTRIBUTOR_SLUGS;
  // SUBSCRIBER or unknown
  return PUBLIC_SLUGS;
}

function serializeStatus(status: PostStatusData, context: string): Record<string, unknown> {
  const base: Record<string, unknown> = {
    name: status.name,
    public: status.public,
    queryable: status.queryable,
    date_floating: status.date_floating,
    slug: status.slug,
  };

  if (context === 'edit') {
    base.private = status.private;
    base.protected = status.protected;
    base.show_in_list = status.show_in_list;
  }

  return base;
}

// ─── GET /api/post-statuses ───
// Unauthenticated: only public statuses (publish)
// Authenticated:   role-based visibility
// edit context requires auth
export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  // edit context requires authentication
  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isContributorOrAbove(auth.role)) return errorJson('permission denied', 403);
  }

  const visibleSlugs = getVisibleSlugs(auth?.role ?? null);

  const result: Record<string, unknown> = {};
  for (const slug of Object.keys(ALL_STATUSES)) {
    if (visibleSlugs.has(slug)) {
      result[slug] = serializeStatus(ALL_STATUSES[slug], context);
    }
  }

  return Response.json(result);
}
