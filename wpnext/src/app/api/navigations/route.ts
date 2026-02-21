import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, errorJson } from '@/lib/auth';
import { Prisma } from '@/generated/prisma/client';

const fmt = (d: Date) => d.toISOString().slice(0, 19);

function serializeNavigation(post: any, context = 'view') {
  const isEdit = context === 'edit';

  const title: Record<string, unknown> = { rendered: post.title };
  if (isEdit) title.raw = post.title;

  const content: Record<string, unknown> = {
    rendered: post.content ?? '',
    protected: false,
  };
  if (isEdit) content.raw = post.content ?? '';

  const base = {
    id: post.id,
    date: fmt(post.publishedAt ?? post.createdAt),
    date_gmt: fmt(post.publishedAtGmt ?? post.createdAtGmt),
    guid: { rendered: post.guid ?? `/?p=${post.id}` },
    link: `/?p=${post.id}`,
    modified: fmt(post.updatedAt),
    modified_gmt: fmt(post.updatedAtGmt),
    slug: post.slug,
    status: post.status.toLowerCase(),
    type: 'wp_navigation',
    title,
    content,
    author: post.authorId,
  };

  if (isEdit) {
    return { ...base, generated_slug: post.slug };
  }

  return base;
}

async function generateUniqueNavigationSlug(base: string, excludeId?: string): Promise<string> {
  let slug = base;
  let attempt = 1;

  while (true) {
    const existing = await prisma.post.findFirst({
      where: {
        slug,
        type: 'WP_NAVIGATION',
        ...(excludeId ? { id: { not: excludeId } } : {}),
      },
    });
    if (!existing) return slug;
    attempt++;
    slug = `${base}-${attempt}`;
  }
}

// ─── GET /api/navigations ───

export async function GET(req: NextRequest) {
  const { searchParams } = req.nextUrl;
  const auth = verifyToken(req);

  const context = searchParams.get('context') ?? 'view';

  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);
  }

  const perPage = Number(searchParams.get('per_page') ?? 10);
  if (perPage > 100) return errorJson('per_page must not exceed 100', 400);

  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const offset = Number(searchParams.get('offset') ?? 0);

  const statusParam = searchParams.get('status');
  if (statusParam && statusParam !== 'publish') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);
  }

  const where: Prisma.PostWhereInput = { type: 'WP_NAVIGATION' };

  if (statusParam) {
    where.status = statusParam.toUpperCase() as any;
  } else {
    where.status = 'PUBLISH';
  }

  const search = searchParams.get('search');
  if (search) {
    where.OR = [
      { title: { contains: search, mode: 'insensitive' } },
      { content: { contains: search, mode: 'insensitive' } },
    ];
  }

  const slugParam = searchParams.get('slug');
  if (slugParam) {
    where.slug = { in: slugParam.split(',').filter(Boolean) };
  }

  const orderbyParam = searchParams.get('orderby') ?? 'date';
  const orderParam = (searchParams.get('order') ?? 'desc') as 'asc' | 'desc';

  let orderBy: Prisma.PostOrderByWithRelationInput | undefined;
  switch (orderbyParam) {
    case 'date': orderBy = { publishedAt: { sort: orderParam, nulls: 'last' } }; break;
    case 'modified': orderBy = { updatedAt: orderParam }; break;
    case 'title': orderBy = { title: orderParam }; break;
    case 'slug': orderBy = { slug: orderParam }; break;
    case 'id': orderBy = { createdAt: orderParam }; break;
    default: orderBy = { publishedAt: { sort: orderParam, nulls: 'last' } };
  }

  const total = await prisma.post.count({ where });
  const skip = offset > 0 ? offset : (page - 1) * perPage;

  const posts = await prisma.post.findMany({
    where,
    ...(orderBy ? { orderBy } : {}),
    skip,
    take: perPage,
  });

  const totalPages = Math.ceil(total / perPage);

  return Response.json({
    items: posts.map((p) => serializeNavigation(p, context)),
    total,
    total_pages: totalPages,
    page,
    per_page: perPage,
  });
}

// ─── POST /api/navigations ───

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const body = await req.json();

  if (!body.title) return errorJson('title is required', 400);

  const status = body.status ?? 'draft';
  const dbStatus = status.toUpperCase();

  const baseSlug = body.slug
    ? body.slug
    : body.title.toLowerCase().replace(/[^a-z0-9\s-]/g, '').replace(/\s+/g, '-').replace(/-+/g, '-').replace(/^-|-$/g, '') || 'navigation';
  const slug = await generateUniqueNavigationSlug(baseSlug);

  const now = new Date();
  const publishedAt = dbStatus === 'PUBLISH' ? now : null;

  const post = await prisma.post.create({
    data: {
      authorId: auth.userId,
      title: body.title,
      slug,
      content: body.content ?? null,
      status: dbStatus as any,
      type: 'WP_NAVIGATION',
      publishedAt,
      publishedAtGmt: publishedAt,
      createdAt: now,
      createdAtGmt: now,
    },
  });

  return Response.json(serializeNavigation(post, 'edit'), { status: 201 });
}
