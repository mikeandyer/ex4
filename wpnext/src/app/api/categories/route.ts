import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, errorJson } from '@/lib/auth';
import { Prisma } from '@/generated/prisma/client';

function serializeCategory(term: any, meta: any[] = [], context = 'view') {
  const metaObj: Record<string, unknown> = {};
  for (const m of meta) {
    metaObj[m.metaKey] = m.metaValue;
  }

  if (context === 'embed') {
    return {
      id: term.id,
      name: term.name,
      slug: term.slug,
      taxonomy: 'category',
      link: `/category/${term.slug}`,
    };
  }

  return {
    id: term.id,
    name: term.name,
    slug: term.slug,
    taxonomy: 'category',
    parent: term.parentId ?? 0,
    count: term.count,
    link: `/category/${term.slug}`,
    description: term.description ?? '',
    meta: metaObj,
  };
}

async function generateUniqueSlug(base: string, excludeId?: string): Promise<string> {
  let slug = base;
  let attempt = 1;

  while (true) {
    const existing = await prisma.term.findFirst({
      where: {
        slug,
        taxonomy: 'CATEGORY',
        ...(excludeId ? { id: { not: excludeId } } : {}),
      },
    });
    if (!existing) return slug;
    attempt++;
    slug = `${base}-${attempt}`;
  }
}

// ─── GET /api/categories ───

export async function GET(req: NextRequest) {
  const { searchParams } = req.nextUrl;
  const auth = verifyToken(req);

  const context = searchParams.get('context') ?? 'view';

  // Context=edit requires auth + Editor+
  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
  }

  // per_page validation
  const perPage = Number(searchParams.get('per_page') ?? 10);
  if (perPage > 100) {
    return errorJson('per_page must not exceed 100', 400);
  }

  const page = Math.max(1, Number(searchParams.get('page') ?? 1));

  // Build where clause
  const where: Prisma.TermWhereInput = { taxonomy: 'CATEGORY' };

  // Search
  const search = searchParams.get('search');
  if (search) {
    where.name = { contains: search, mode: 'insensitive' };
  }

  // Parent filter
  const parentParam = searchParams.get('parent');
  if (parentParam !== null) {
    if (parentParam === '0' || parentParam === '') {
      where.parentId = null;
    } else {
      where.parentId = parentParam;
    }
  }

  // hide_empty
  const hideEmpty = searchParams.get('hide_empty');
  if (hideEmpty === 'true') {
    where.count = { gt: 0 };
  }

  // Include specific IDs
  const includeParam = searchParams.get('include');
  const includeIds = includeParam ? includeParam.split(',').filter(Boolean) : null;
  if (includeIds) {
    where.id = { in: includeIds };
  }

  // Exclude specific IDs
  const excludeParam = searchParams.get('exclude');
  if (excludeParam) {
    const excludeIds = excludeParam.split(',').filter(Boolean);
    if (excludeIds.length > 0) {
      if (includeIds) {
        // Already constrained by include; also exclude
        where.id = { in: includeIds.filter((id) => !excludeIds.includes(id)) };
      } else {
        where.id = { notIn: excludeIds };
      }
    }
  }

  // Slug filter
  const slugParam = searchParams.get('slug');
  if (slugParam) {
    const slugs = slugParam.split(',').filter(Boolean);
    where.slug = { in: slugs };
  }

  // Post filter — return only categories associated with the given post
  const postParam = searchParams.get('post');
  if (postParam) {
    where.termRelationships = {
      some: { postId: postParam },
    };
  }

  // Sorting
  const orderbyParam = searchParams.get('orderby') ?? 'name';
  const orderParam = (searchParams.get('order') ?? 'asc') as 'asc' | 'desc';

  let orderBy: Prisma.TermOrderByWithRelationInput | undefined;

  switch (orderbyParam) {
    case 'name':
      orderBy = { name: orderParam };
      break;
    case 'id':
      orderBy = { id: orderParam };
      break;
    case 'slug':
      orderBy = { slug: orderParam };
      break;
    case 'count':
      orderBy = { count: orderParam };
      break;
    case 'description':
      orderBy = { description: orderParam };
      break;
    case 'include':
      // Will handle after query
      orderBy = undefined;
      break;
    default:
      orderBy = { name: orderParam };
  }

  // Count total
  const total = await prisma.term.count({ where });

  // Fetch terms
  const terms = await prisma.term.findMany({
    where,
    include: {
      meta: true,
    },
    ...(orderBy ? { orderBy } : {}),
    skip: (page - 1) * perPage,
    take: perPage,
  });

  // Handle orderby=include (preserve include array order)
  let serialized: ReturnType<typeof serializeCategory>[];
  if (orderbyParam === 'include' && includeIds) {
    const termsMap = new Map(terms.map((t) => [t.id, t]));
    const ordered = includeIds.map((id) => termsMap.get(id)).filter(Boolean);
    serialized = ordered.map((t) => serializeCategory(t!, t!.meta, context));
  } else {
    serialized = terms.map((t) => serializeCategory(t, t.meta, context));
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

// ─── POST /api/categories ───

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const body = await req.json();

  // Name required
  if (!body.name || body.name.trim() === '') {
    return errorJson('name is required', 400);
  }

  // Parent validation
  let parentId: string | null = null;
  if (body.parent !== undefined && body.parent !== null && body.parent !== 0 && body.parent !== '0' && body.parent !== '') {
    const parentTerm = await prisma.term.findFirst({
      where: { id: String(body.parent), taxonomy: 'CATEGORY' },
    });
    if (!parentTerm) {
      return errorJson('parent category not found', 400);
    }
    parentId = parentTerm.id;
  }

  // Slug generation
  const baseSlug = body.slug
    ? body.slug.toLowerCase()
    : body.name.toLowerCase().replace(/\s+/g, '-');
  const slug = await generateUniqueSlug(baseSlug);

  // Create term
  const term = await prisma.term.create({
    data: {
      name: body.name,
      slug,
      taxonomy: 'CATEGORY',
      description: body.description ?? null,
      parentId,
      count: 0,
    },
  });

  // Handle meta
  if (body.meta && typeof body.meta === 'object') {
    for (const [key, value] of Object.entries(body.meta)) {
      await prisma.termMeta.upsert({
        where: { termId_metaKey: { termId: term.id, metaKey: key } },
        update: { metaValue: String(value) },
        create: { termId: term.id, metaKey: key, metaValue: String(value) },
      });
    }
  }

  // Fetch meta for response
  const meta = await prisma.termMeta.findMany({ where: { termId: term.id } });

  return Response.json(serializeCategory(term, meta, 'edit'), { status: 201 });
}
