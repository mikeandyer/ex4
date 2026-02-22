import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import {
  verifyToken,
  isEditorOrAbove,
  isContributorOrAbove,
  errorJson,
} from '@/lib/auth';
import {
  serializePost,
  generatePageSlug,
  canSetStatus,
  statusToDb,
  openClosedToDb,
  findPostWithRelations,
} from '@/lib/posts';
import { Prisma } from '@/generated/prisma/client';

const VALID_PAGE_TEMPLATES = ['', 'full-width'];

function validatePageTemplate(template: string | undefined): string | null {
  if (template === undefined) return null;
  if (!VALID_PAGE_TEMPLATES.includes(template)) return 'invalid page template';
  return null;
}

function serializePage(
  post: NonNullable<Awaited<ReturnType<typeof findPostWithRelations>>>,
  context: string = 'view',
) {
  const base = serializePost(post, context) as Record<string, unknown>;
  // Remove post-specific fields not relevant to pages
  delete base.format;
  delete base.categories;
  delete base.tags;
  delete base.sticky;
  // Add page-specific fields
  base.parent = post.parentId ?? 0;
  base.menu_order = post.menuOrder;
  return base;
}

// ─── POST /api/pages ───

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  if (!isContributorOrAbove(auth.role)) {
    return errorJson('permission denied', 403);
  }

  const body = await req.json();

  // Title validation
  if (!body.title) return errorJson('title is required', 400);
  if (body.title.length > 200) return errorJson('title must not exceed 200 characters', 400);

  // Template validation
  if (body.template !== undefined) {
    const templateErr = validatePageTemplate(body.template);
    if (templateErr) return errorJson(templateErr, 400);
  }

  // Status restrictions
  const status = body.status ?? 'draft';
  if (!canSetStatus(auth.role, status)) {
    return errorJson('permission denied', 403);
  }

  // Future status requires date
  if (status === 'future' && !body.date) {
    return errorJson('date is required for future status', 400);
  }

  // Author assignment: Editor+ only
  const authorId = body.author ?? auth.userId;
  if (body.author && body.author !== auth.userId && !isEditorOrAbove(auth.role)) {
    return errorJson('permission denied', 403);
  }

  // Validate parent page if provided
  let parentId: string | null = null;
  if (body.parent !== undefined && body.parent !== null && body.parent !== 0 && body.parent !== '') {
    const parentPage = await prisma.post.findFirst({
      where: { id: body.parent, type: 'PAGE' },
    });
    if (!parentPage) {
      return errorJson('parent page not found', 400);
    }
    parentId = body.parent;
  }

  // Generate slug
  const slug = body.slug ?? await generatePageSlug(body.title);

  // Build page data
  const dbStatus = statusToDb(status);
  const now = new Date();
  const normalizeDate = (d: string) =>
    d.includes('Z') || d.includes('+') || /[+-]\d{2}:\d{2}$/.test(d) ? d : d + 'Z';

  const publishedAt = (dbStatus === 'PUBLISH')
    ? now
    : body.date ? new Date(normalizeDate(body.date)) : null;

  const page = await prisma.post.create({
    data: {
      authorId,
      title: body.title,
      slug,
      content: body.content ?? null,
      excerpt: body.excerpt ?? null,
      status: dbStatus as any,
      type: 'PAGE',
      commentStatus: body.comment_status ? openClosedToDb(body.comment_status) as any : 'OPEN',
      pingStatus: body.ping_status ? openClosedToDb(body.ping_status) as any : 'OPEN',
      password: body.password ?? null,
      template: body.template ?? '',
      parentId,
      menuOrder: body.menu_order ?? 0,
      publishedAt,
      publishedAtGmt: publishedAt,
      createdAt: now,
      createdAtGmt: now,
    },
  });

  // Create meta
  if (body.meta && typeof body.meta === 'object') {
    const metaEntries = Object.entries(body.meta as Record<string, string>);
    if (metaEntries.length > 0) {
      await prisma.postMeta.createMany({
        data: metaEntries.map(([key, value]) => ({
          postId: page.id,
          metaKey: key,
          metaValue: String(value),
        })),
      });
    }
  }

  // Re-fetch with relations for serialization
  const created = await findPostWithRelations(page.id);
  return Response.json(serializePage(created!, 'edit'), { status: 201 });
}

// ─── GET /api/pages ───

export async function GET(req: NextRequest) {
  const { searchParams } = req.nextUrl;
  const auth = verifyToken(req);

  const context = searchParams.get('context') ?? 'view';
  const statusParam = searchParams.get('status');
  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const perPage = Number(searchParams.get('per_page') ?? 10);
  const offset = Number(searchParams.get('offset') ?? 0);

  // Context=edit requires auth
  if (context === 'edit' && !auth) {
    return errorJson('authentication required', 401);
  }

  // per_page validation
  if (perPage > 100) {
    return errorJson('per_page must not exceed 100', 400);
  }

  // Status filtering with auth
  if (statusParam && statusParam !== 'publish' && !auth) {
    return errorJson('authentication required', 401);
  }

  // Build where clause
  const where: Prisma.PostWhereInput = { type: 'PAGE' };

  // Status filter
  if (statusParam) {
    const dbStatus = statusToDb(statusParam);
    where.status = dbStatus as any;

    // Author can only see own non-publish pages; Editor+ sees all
    if (statusParam !== 'publish' && auth && !isEditorOrAbove(auth.role)) {
      where.authorId = auth.userId;
    }
  } else {
    // Default: only published pages
    where.status = 'PUBLISH';
  }

  // Author filter
  const authorParam = searchParams.get('author');
  if (authorParam) {
    where.authorId = authorParam;
  }

  // Author exclude
  const authorExclude = searchParams.get('author_exclude');
  if (authorExclude) {
    where.authorId = { not: authorExclude };
  }

  // Include specific page IDs (supports include[] or include=id1,id2)
  const includeArrayParams = searchParams.getAll('include[]');
  const includeParam = searchParams.get('include');
  const includeIds = includeArrayParams.length > 0 ? includeArrayParams : (includeParam ? includeParam.split(',') : null);
  if (includeIds) {
    where.id = { in: includeIds };
  }

  // Exclude specific page IDs (supports exclude[] or exclude=id1,id2)
  const excludeArrayParams = searchParams.getAll('exclude[]');
  const excludeParam = searchParams.get('exclude');
  const excludeIds = excludeArrayParams.length > 0 ? excludeArrayParams : (excludeParam ? excludeParam.split(',') : null);
  if (excludeIds) {
    where.id = { notIn: excludeIds };
  }

  // Slug filter (supports slug[] or slug=slug1,slug2)
  const slugArrayParams = searchParams.getAll('slug[]');
  const slugParam = searchParams.get('slug');
  const slugIds = slugArrayParams.length > 0 ? slugArrayParams : (slugParam ? slugParam.split(',') : null);
  if (slugIds) {
    where.slug = { in: slugIds };
  }

  // Parent filter
  const parentParams = searchParams.getAll('parent[]');
  if (parentParams.length > 0) {
    const parentConditions: Prisma.PostWhereInput[] = [];
    for (const p of parentParams) {
      if (p === '0') {
        parentConditions.push({ parentId: null });
      } else {
        parentConditions.push({ parentId: p });
      }
    }
    if (parentConditions.length === 1) {
      Object.assign(where, parentConditions[0]);
    } else {
      where.OR = parentConditions;
    }
  }

  // Parent exclude filter: include pages with no parent OR parentId not in excluded set
  // (NOT approach excludes NULL parentId rows in SQL, so use OR instead)
  const parentExcludeParams = searchParams.getAll('parent_exclude[]');
  if (parentExcludeParams.length > 0) {
    where.AND = [
      ...(where.AND as any[] ?? []),
      {
        OR: [
          { parentId: null },
          { parentId: { notIn: parentExcludeParams } },
        ],
      },
    ];
  }

  // Date range filters
  const after = searchParams.get('after');
  const before = searchParams.get('before');
  if (after || before) {
    where.publishedAt = {};
    if (after) (where.publishedAt as any).gt = new Date(after);
    if (before) (where.publishedAt as any).lt = new Date(before);
  }

  // Modified date filter
  const modifiedAfter = searchParams.get('modified_after');
  if (modifiedAfter) {
    where.updatedAt = { gt: new Date(modifiedAfter) };
  }

  // Search
  const search = searchParams.get('search');
  const searchColumnsArrayParam = searchParams.getAll('search_columns[]');
  const searchColumnsParam = searchParams.get('search_columns');
  if (search) {
    const searchColumns = searchColumnsArrayParam.length > 0 ? searchColumnsArrayParam : (searchColumnsParam ? searchColumnsParam.split(',') : ['title', 'content', 'excerpt']);
    const orConditions: Prisma.PostWhereInput[] = [];
    if (searchColumns.includes('title')) {
      orConditions.push({ title: { contains: search, mode: 'insensitive' } });
    }
    if (searchColumns.includes('content')) {
      orConditions.push({ content: { contains: search, mode: 'insensitive' } });
    }
    if (searchColumns.includes('excerpt')) {
      orConditions.push({ excerpt: { contains: search, mode: 'insensitive' } });
    }
    where.OR = orConditions;
  }

  // Sorting
  const orderbyParam = searchParams.get('orderby') ?? 'date';
  const orderParam = (searchParams.get('order') ?? 'desc') as 'asc' | 'desc';

  let orderBy: Prisma.PostOrderByWithRelationInput | undefined;

  switch (orderbyParam) {
    case 'date':
      orderBy = { publishedAt: { sort: orderParam, nulls: 'last' } };
      break;
    case 'modified':
      orderBy = { updatedAt: orderParam };
      break;
    case 'title':
      orderBy = { title: orderParam };
      break;
    case 'slug':
      orderBy = { slug: orderParam };
      break;
    case 'id':
      orderBy = { id: orderParam };
      break;
    case 'author':
      orderBy = { authorId: orderParam };
      break;
    case 'menu_order':
      orderBy = { menuOrder: orderParam };
      break;
    case 'include':
      orderBy = undefined;
      break;
    case 'relevance':
      orderBy = { title: orderParam };
      break;
    default:
      orderBy = { createdAt: orderParam };
  }

  // Count total
  let total: number;
  let pages: Awaited<ReturnType<typeof prisma.post.findMany>>;
  try {
    total = await prisma.post.count({ where });

    // Calculate skip
    const skip = offset > 0 ? offset : (page - 1) * perPage;

    // Fetch pages
    pages = await prisma.post.findMany({
      where,
      include: {
        meta: true,
        termRelationships: { include: { term: true } },
      },
      ...(orderBy ? { orderBy } : {}),
      skip,
      take: perPage,
    });
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : String(err);
    console.error('[pages GET] Prisma error:', msg, 'where:', JSON.stringify(where));
    return errorJson('query error: ' + msg, 500);
  }

  // Handle orderby=include (preserve include array order)
  let serialized: ReturnType<typeof serializePage>[];
  if (orderbyParam === 'include' && includeIds) {
    const pagesMap = new Map(pages.map((p) => [p.id, p]));
    const ordered = includeIds.map((id) => pagesMap.get(id)).filter(Boolean);
    serialized = ordered.map((p) => serializePage(p!, context));
  } else {
    serialized = pages.map((p) => serializePage(p, context));
  }

  const totalPages = Math.ceil(total / perPage);

  return Response.json({
    items: serialized,
    total,
    total_pages: totalPages,
    page,
    per_page: perPage,
  });
}
