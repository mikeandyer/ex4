import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, errorJson } from '@/lib/auth';
import { generateSlug } from '@/lib/posts';
import { Prisma } from '@/generated/prisma/client';

const BLOCK_EMBED_FIELDS = new Set(['id', 'date', 'slug', 'type', 'title', 'author', 'link']);

function serializeBlock(
  post: {
    id: string;
    title: string;
    slug: string;
    content: string | null;
    status: string;
    type: string;
    authorId: string;
    featuredMediaId: string | null;
    password: string | null;
    publishedAt: Date | null;
    createdAt: Date;
    updatedAt: Date;
    createdAtGmt: Date;
    updatedAtGmt: Date;
    publishedAtGmt: Date | null;
    meta: { metaKey: string; metaValue: string | null }[];
  },
  context: string = 'view',
) {
  const isEdit = context === 'edit';
  const isEmbed = context === 'embed';
  const hasPassword = !!post.password;

  const fmt = (d: Date) => d.toISOString().slice(0, 19);

  const title: Record<string, unknown> = { rendered: post.title };
  if (isEdit) title.raw = post.title;

  const content: Record<string, unknown> = {
    rendered: post.content ?? '',
    protected: hasPassword,
  };
  if (isEdit) content.raw = post.content ?? '';

  const metaObj: Record<string, string | null> = {};
  for (const m of post.meta) {
    metaObj[m.metaKey] = m.metaValue;
  }

  const full: Record<string, unknown> = {
    id: post.id,
    date: fmt(post.publishedAt ?? post.createdAt),
    date_gmt: fmt(post.publishedAtGmt ?? post.createdAtGmt),
    guid: `/?p=${post.id}`,
    link: `/?p=${post.id}`,
    modified: fmt(post.updatedAt),
    modified_gmt: fmt(post.updatedAtGmt),
    slug: post.slug,
    status: post.status.toLowerCase(),
    type: post.type.toLowerCase(),
    title,
    content,
    author: post.authorId,
    featured_media: post.featuredMediaId ?? '',
    template: '',
    meta: metaObj,
  };

  if (isEdit) {
    full.password = post.password ?? '';
    full.generated_slug = post.slug;
    full.permalink_template = `/?p=${post.id}`;
  }

  if (isEmbed) {
    const result: Record<string, unknown> = {};
    for (const key of Object.keys(full)) {
      if (BLOCK_EMBED_FIELDS.has(key)) result[key] = full[key];
    }
    return result;
  }

  return full;
}

// ─── GET /api/blocks ───
// Requires: Editor+ auth
// Returns: paginated { items, total, total_pages, page, per_page }

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';
  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const perPage = Number(searchParams.get('per_page') ?? 10);
  if (perPage > 100) return errorJson('per_page must not exceed 100', 400);

  const where: Prisma.PostWhereInput = { type: 'WP_BLOCK' };

  // Status filter
  const statusParam = searchParams.get('status');
  if (statusParam) {
    where.status = statusParam.toUpperCase() as any;
  } else {
    where.status = 'PUBLISH';
  }

  // Search
  const search = searchParams.get('search');
  if (search) {
    where.OR = [
      { title: { contains: search, mode: 'insensitive' } },
      { content: { contains: search, mode: 'insensitive' } },
    ];
  }

  // Sorting
  const orderbyParam = searchParams.get('orderby') ?? 'date';
  const orderParam = (searchParams.get('order') ?? 'desc') as 'asc' | 'desc';

  let orderBy: Prisma.PostOrderByWithRelationInput;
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
    case 'relevance':
      orderBy = { title: orderParam };
      break;
    default:
      orderBy = { publishedAt: { sort: orderParam, nulls: 'last' } };
  }

  const total = await prisma.post.count({ where });
  const posts = await prisma.post.findMany({
    where,
    include: { meta: true },
    orderBy,
    skip: (page - 1) * perPage,
    take: perPage,
  });

  const totalPages = Math.ceil(total / perPage);

  return Response.json({
    items: posts.map((p) => serializeBlock(p, context)),
    total,
    total_pages: totalPages,
    page,
    per_page: perPage,
  });
}

// ─── POST /api/blocks ───
// Requires: Editor+ auth
// Returns: 201 with created block

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const body = await req.json();
  if (!body.title) return errorJson('title is required', 400);

  const status = body.status ?? 'draft';
  const slug = body.slug ?? (await generateSlugForBlock(body.title));

  const now = new Date();
  const dbStatus = status.toUpperCase();
  const publishedAt =
    dbStatus === 'PUBLISH'
      ? now
      : body.date
      ? new Date(body.date)
      : null;

  const post = await prisma.post.create({
    data: {
      authorId: auth.userId,
      title: body.title,
      slug,
      content: body.content ?? null,
      status: dbStatus as any,
      type: 'WP_BLOCK' as any,
      password: body.password ?? null,
      publishedAt,
      publishedAtGmt: publishedAt,
      createdAt: now,
      createdAtGmt: now,
    },
    include: { meta: true },
  });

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

  const created = await prisma.post.findUnique({
    where: { id: post.id },
    include: { meta: true },
  });

  return Response.json(serializeBlock(created!, 'edit'), { status: 201 });
}

async function generateSlugForBlock(title: string, excludeId?: string): Promise<string> {
  const base =
    title
      .toLowerCase()
      .replace(/[^a-z0-9\s-]/g, '')
      .replace(/\s+/g, '-')
      .replace(/-+/g, '-')
      .replace(/^-|-$/g, '') || 'block';

  let candidate = base;
  let suffix = 2;

  while (true) {
    const existing = await prisma.post.findFirst({
      where: {
        slug: candidate,
        type: 'WP_BLOCK',
        ...(excludeId ? { id: { not: excludeId } } : {}),
      },
    });
    if (!existing) return candidate;
    candidate = `${base}-${suffix}`;
    suffix++;
  }
}
