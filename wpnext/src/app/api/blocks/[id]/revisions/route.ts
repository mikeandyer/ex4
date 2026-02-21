import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, canEditPost, errorJson } from '@/lib/auth';
import { Prisma } from '@/generated/prisma/client';

function serializeRevision(
  post: {
    id: string;
    title: string;
    slug: string;
    content: string | null;
    status: string;
    type: string;
    authorId: string;
    parentId: string | null;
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
  const fmt = (d: Date) => d.toISOString().slice(0, 19);

  const title: Record<string, unknown> = { rendered: post.title };
  if (isEdit) title.raw = post.title;

  const content: Record<string, unknown> = { rendered: post.content ?? '' };
  if (isEdit) content.raw = post.content ?? '';

  const base = {
    id: post.id,
    author: post.authorId,
    date: fmt(post.publishedAt ?? post.createdAt),
    date_gmt: fmt(post.publishedAtGmt ?? post.createdAtGmt),
    modified: fmt(post.updatedAt),
    modified_gmt: fmt(post.updatedAtGmt),
    parent: post.parentId ?? '',
    slug: post.slug,
    guid: { rendered: `/?p=${post.id}` },
    title,
    content,
  };

  if (context === 'embed') {
    return { id: base.id, author: base.author, date: base.date, parent: base.parent };
  }

  return base;
}

// ─── GET /api/blocks/[id]/revisions ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  // Find parent block
  const block = await prisma.post.findUnique({ where: { id } });
  if (!block || block.type !== 'WP_BLOCK') return errorJson('block not found', 404);

  // Permission: must be able to edit the block
  if (!canEditPost(auth.role, block.authorId, auth.userId)) {
    return errorJson('permission denied', 403);
  }

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';
  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const perPage = Number(searchParams.get('per_page') ?? 10);
  if (perPage > 100) return errorJson('per_page must not exceed 100', 400);

  const offset = Number(searchParams.get('offset') ?? 0);

  const where: Prisma.PostWhereInput = {
    parentId: id,
    type: 'REVISION',
  };

  // Search
  const search = searchParams.get('search');
  if (search) {
    where.OR = [
      { title: { contains: search, mode: 'insensitive' } },
    ];
  }

  // Include/Exclude filters
  const includeParam = searchParams.get('include');
  const excludeParam = searchParams.get('exclude');

  if (includeParam) {
    const includeIds = includeParam.split(',').map((s) => s.trim());
    // Resolve mapped IDs if needed (step defs may pass IDs directly)
    where.id = { in: includeIds };
  }

  if (excludeParam) {
    const excludeIds = excludeParam.split(',').map((s) => s.trim());
    where.id = { notIn: excludeIds };
  }

  // Sorting
  const orderbyParam = searchParams.get('orderby') ?? 'date';
  const orderParam = (searchParams.get('order') ?? 'desc') as 'asc' | 'desc';

  let orderBy: Prisma.PostOrderByWithRelationInput;
  switch (orderbyParam) {
    case 'date':
      orderBy = { createdAt: orderParam };
      break;
    case 'id':
      orderBy = { createdAt: orderParam };
      break;
    case 'slug':
      orderBy = { slug: orderParam };
      break;
    default:
      orderBy = { createdAt: orderParam };
  }

  const total = await prisma.post.count({ where });
  const skip = offset > 0 ? offset : (page - 1) * perPage;

  const revisions = await prisma.post.findMany({
    where,
    include: { meta: true },
    orderBy,
    skip,
    take: perPage,
  });

  return Response.json({
    items: revisions.map((r) => serializeRevision(r, context)),
    total,
    total_pages: Math.ceil(total / perPage),
    page,
    per_page: perPage,
  });
}
