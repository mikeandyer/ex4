import { NextRequest } from 'next/server';
import { verifyToken, isEditorOrAbove, isAuthorOrAbove, isContributorOrAbove, errorJson } from '@/lib/auth';

// ─── WordPress built-in post statuses (code-registered, no DB) ───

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

// ─── GET /api/post-statuses/[slug] ───
// Public statuses (publish): no auth required
// Non-public statuses: require authentication
// edit context: requires Contributor+ (not Subscriber)
export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ slug: string }> },
) {
  const { slug } = await params;
  const auth = verifyToken(req);
  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  // Resolve status — treat empty/missing slug as not found
  const status = slug ? ALL_STATUSES[slug] : undefined;

  if (!status) {
    return errorJson('status not found', 404);
  }

  // edit context requires auth and Contributor+
  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isContributorOrAbove(auth.role)) return errorJson('permission denied', 403);
  }

  // Non-public statuses require authentication
  if (!status.public && !auth) {
    return errorJson('authentication required', 401);
  }

  return Response.json(serializeStatus(status, context));
}
