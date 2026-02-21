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
  generateSlug,
  validateFormat,
  canSetStatus,
  statusToDb,
  formatToDb,
  openClosedToDb,
  findPostWithRelations,
} from '@/lib/posts';
import { Prisma } from '@/generated/prisma/client';

// ─── POST /api/posts ───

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

  // Format validation
  if (body.format !== undefined) {
    const formatErr = validateFormat(body.format);
    if (formatErr) return errorJson(formatErr, 400);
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

  // Sticky: Editor+ only
  if (body.sticky === true && !isEditorOrAbove(auth.role)) {
    return errorJson('permission denied', 403);
  }

  // Author assignment: Editor+ only
  const authorId = body.author ?? auth.userId;
  if (body.author && body.author !== auth.userId && !isEditorOrAbove(auth.role)) {
    return errorJson('permission denied', 403);
  }

  // Validate category/tag term IDs exist
  if (body.categories?.length > 0) {
    const cats = await prisma.term.findMany({
      where: { id: { in: body.categories }, taxonomy: 'CATEGORY' },
    });
    if (cats.length !== body.categories.length) {
      return errorJson('invalid term id', 400);
    }
  }
  if (body.tags?.length > 0) {
    const tags = await prisma.term.findMany({
      where: { id: { in: body.tags }, taxonomy: 'TAG' },
    });
    if (tags.length !== body.tags.length) {
      return errorJson('invalid term id', 400);
    }
  }

  // Generate slug
  const slug = body.slug ?? await generateSlug(body.title);

  // Build post data
  const dbStatus = statusToDb(status);
  const now = new Date();
  // Normalize date strings without timezone to UTC
  const normalizeDate = (d: string) =>
    d.includes('Z') || d.includes('+') || /[+-]\d{2}:\d{2}$/.test(d) ? d : d + 'Z';

  const publishedAt = (dbStatus === 'PUBLISH')
    ? now
    : body.date ? new Date(normalizeDate(body.date)) : null;

  const post = await prisma.post.create({
    data: {
      authorId,
      title: body.title,
      slug,
      content: body.content ?? null,
      excerpt: body.excerpt ?? null,
      status: dbStatus as any,
      format: body.format ? formatToDb(body.format) as any : 'STANDARD',
      commentStatus: body.comment_status ? openClosedToDb(body.comment_status) as any : 'OPEN',
      pingStatus: body.ping_status ? openClosedToDb(body.ping_status) as any : 'OPEN',
      sticky: body.sticky ?? false,
      password: body.password ?? null,
      publishedAt,
      publishedAtGmt: publishedAt,
      createdAt: now,
      createdAtGmt: now,
    },
  });

  // Create term relationships
  const termData = [
    ...(body.categories ?? []).map((termId: string) => ({ postId: post.id, termId })),
    ...(body.tags ?? []).map((termId: string) => ({ postId: post.id, termId })),
  ];
  if (termData.length > 0) {
    await prisma.termRelationship.createMany({ data: termData });
  }

  // Create meta
  if (body.meta && typeof body.meta === 'object') {
    const metaEntries = Object.entries(body.meta as Record<string, string>);
    if (metaEntries.length > 0) {
      await prisma.postMeta.createMany({
        data: metaEntries.map(([key, value]) => ({
          postId: post.id,
          metaKey: key,
          metaValue: String(value),
        })),
      });
    }
  }

  // Re-fetch with relations for serialization
  const created = await findPostWithRelations(post.id);
  return Response.json(serializePost(created!, 'edit'), { status: 201 });
}

// ─── GET /api/posts ───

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
  const where: Prisma.PostWhereInput = { type: 'POST' };

  // Status filter
  if (statusParam) {
    const dbStatus = statusToDb(statusParam);
    where.status = dbStatus as any;

    // Author can only see own non-publish posts; Editor+ sees all
    if (statusParam !== 'publish' && auth && !isEditorOrAbove(auth.role)) {
      where.authorId = auth.userId;
    }
  } else {
    // Default: only published posts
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

  // Include specific post IDs
  const includeParam = searchParams.get('include');
  const includeIds = includeParam ? includeParam.split(',') : null;
  if (includeIds) {
    where.id = { in: includeIds };
  }

  // Exclude specific post IDs
  const excludeParam = searchParams.get('exclude');
  if (excludeParam) {
    const excludeIds = excludeParam.split(',');
    where.id = { notIn: excludeIds };
  }

  // Slug filter
  const slugParam = searchParams.get('slug');
  if (slugParam) {
    const slugs = slugParam.split(',');
    where.slug = { in: slugs };
  }

  // Sticky filter
  const stickyParam = searchParams.get('sticky');
  if (stickyParam !== null) {
    where.sticky = stickyParam === 'true';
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
  const searchColumnsParam = searchParams.get('search_columns');
  if (search) {
    const searchColumns = searchColumnsParam ? searchColumnsParam.split(',') : ['title', 'content', 'excerpt'];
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

  // Taxonomy filters
  const categoriesParam = searchParams.get('categories');
  const categoriesExclude = searchParams.get('categories_exclude');
  const tagsParam = searchParams.get('tags');
  const tagsExclude = searchParams.get('tags_exclude');
  const taxRelation = searchParams.get('tax_relation') ?? 'OR';

  const taxonomyConditions: Prisma.PostWhereInput[] = [];

  if (categoriesParam) {
    const catIds = categoriesParam.split(',');
    taxonomyConditions.push({
      termRelationships: {
        some: { termId: { in: catIds }, term: { taxonomy: 'CATEGORY' } },
      },
    });
  }

  if (tagsParam) {
    const tagIds = tagsParam.split(',');
    taxonomyConditions.push({
      termRelationships: {
        some: { termId: { in: tagIds }, term: { taxonomy: 'TAG' } },
      },
    });
  }

  if (taxonomyConditions.length > 0) {
    if (taxRelation === 'AND') {
      where.AND = [...(where.AND as any[] ?? []), ...taxonomyConditions];
    } else {
      // OR: post matches if any taxonomy condition is met
      where.AND = [...(where.AND as any[] ?? []), { OR: taxonomyConditions }];
    }
  }

  // Categories exclude
  if (categoriesExclude) {
    const catExIds = categoriesExclude.split(',');
    where.AND = [
      ...(where.AND as any[] ?? []),
      {
        NOT: {
          termRelationships: {
            some: { termId: { in: catExIds }, term: { taxonomy: 'CATEGORY' } },
          },
        },
      },
    ];
  }

  // Tags exclude
  if (tagsExclude) {
    const tagExIds = tagsExclude.split(',');
    where.AND = [
      ...(where.AND as any[] ?? []),
      {
        NOT: {
          termRelationships: {
            some: { termId: { in: tagExIds }, term: { taxonomy: 'TAG' } },
          },
        },
      },
    ];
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
      orderBy = { createdAt: orderParam };
      break;
    case 'author':
      orderBy = { authorId: orderParam };
      break;
    case 'include':
      // Will handle after query
      orderBy = undefined;
      break;
    case 'relevance':
      // For relevance, sort by title match first (approximation)
      orderBy = { title: orderParam };
      break;
    default:
      orderBy = { createdAt: orderParam };
  }

  // Count total
  const total = await prisma.post.count({ where });

  // Calculate skip
  const skip = offset > 0 ? offset : (page - 1) * perPage;

  // Fetch posts
  const posts = await prisma.post.findMany({
    where,
    include: {
      meta: true,
      termRelationships: { include: { term: true } },
    },
    ...(orderBy ? { orderBy } : {}),
    skip,
    take: perPage,
  });

  // Handle orderby=include (preserve include array order)
  let serialized: ReturnType<typeof serializePost>[];
  if (orderbyParam === 'include' && includeIds) {
    const postsMap = new Map(posts.map((p) => [p.id, p]));
    const ordered = includeIds.map((id) => postsMap.get(id)).filter(Boolean);
    serialized = ordered.map((p) => serializePost(p!, context));
  } else {
    serialized = posts.map((p) => serializePost(p, context));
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
