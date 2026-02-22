import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, errorJson } from '@/lib/auth';
import { Prisma } from '@/generated/prisma/client';

function serializeTag(term: any, meta: any[] = [], context = 'view') {
  const metaObj: Record<string, unknown> = {};
  for (const m of meta) {
    metaObj[m.metaKey] = m.metaValue;
  }

  const base = {
    id: term.id,
    name: term.name,
    slug: term.slug,
    taxonomy: 'post_tag',
    count: term.count,
    link: `/tag/${term.slug}`,
  };

  if (context === 'embed') {
    const { count: _count, ...embedBase } = base;
    return embedBase;
  }

  return {
    ...base,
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
        taxonomy: 'TAG',
        ...(excludeId ? { id: { not: excludeId } } : {}),
      },
    });
    if (!existing) return slug;
    attempt++;
    slug = `${base}-${attempt}`;
  }
}

// ─── GET /api/tags ───

export async function GET(req: NextRequest) {
  const { searchParams } = req.nextUrl;
  const auth = verifyToken(req);

  const context = searchParams.get('context') ?? 'view';

  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
  }

  const perPage = Number(searchParams.get('per_page') ?? 10);
  if (perPage > 100) {
    return errorJson('per_page must not exceed 100', 400);
  }

  const page = Math.max(1, Number(searchParams.get('page') ?? 1));

  const where: Prisma.TermWhereInput = { taxonomy: 'TAG' };

  const search = searchParams.get('search');
  if (search) {
    where.name = { contains: search, mode: 'insensitive' };
  }

  const hideEmpty = searchParams.get('hide_empty');
  if (hideEmpty === 'true') {
    where.count = { gt: 0 };
  }

  const includeParam = searchParams.get('include');
  const includeIds = includeParam ? includeParam.split(',').filter(Boolean) : null;
  if (includeIds) {
    where.id = { in: includeIds };
  }

  const excludeParam = searchParams.get('exclude');
  if (excludeParam) {
    const excludeIds = excludeParam.split(',').filter(Boolean);
    if (excludeIds.length > 0) {
      if (includeIds) {
        where.id = { in: includeIds.filter((id) => !excludeIds.includes(id)) };
      } else {
        where.id = { notIn: excludeIds };
      }
    }
  }

  const slugParam = searchParams.get('slug');
  if (slugParam) {
    const slugs = slugParam.split(',').filter(Boolean);
    where.slug = { in: slugs };
  }

  const postParam = searchParams.get('post');
  if (postParam) {
    where.termRelationships = {
      some: { postId: postParam },
    };
  }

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
      orderBy = undefined;
      break;
    default:
      orderBy = { name: orderParam };
  }

  const total = await prisma.term.count({ where });

  const terms = await prisma.term.findMany({
    where,
    include: { meta: true },
    ...(orderBy ? { orderBy } : {}),
    skip: (page - 1) * perPage,
    take: perPage,
  });

  let serialized: ReturnType<typeof serializeTag>[];
  if (orderbyParam === 'include' && includeIds) {
    const termsMap = new Map(terms.map((t) => [t.id, t]));
    const ordered = includeIds.map((id) => termsMap.get(id)).filter(Boolean);
    serialized = ordered.map((t) => serializeTag(t!, t!.meta, context));
  } else {
    serialized = terms.map((t) => serializeTag(t, t.meta, context));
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

// ─── POST /api/tags ───

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const body = await req.json();

  if (!body.name || body.name.trim() === '') {
    return errorJson('name is required', 400);
  }

  const baseSlug = body.slug
    ? body.slug.toLowerCase()
    : body.name.toLowerCase().replace(/\s+/g, '-');
  const slug = await generateUniqueSlug(baseSlug);

  const term = await prisma.term.create({
    data: {
      name: body.name,
      slug,
      taxonomy: 'TAG',
      description: body.description ?? null,
      count: 0,
    },
  });

  if (body.meta && typeof body.meta === 'object') {
    for (const [key, value] of Object.entries(body.meta)) {
      await prisma.termMeta.upsert({
        where: { termId_metaKey: { termId: term.id, metaKey: key } },
        update: { metaValue: String(value) },
        create: { termId: term.id, metaKey: key, metaValue: String(value) },
      });
    }
  }

  const meta = await prisma.termMeta.findMany({ where: { termId: term.id } });

  return Response.json(serializeTag(term, meta, 'edit'), { status: 201 });
}
