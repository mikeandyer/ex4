import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, errorJson } from '@/lib/auth';
import { Prisma } from '@/generated/prisma/client';

const fmt = (d: Date) => d.toISOString().slice(0, 19);

function serializeRevision(post: any, context = 'view') {
  const isEdit = context === 'edit';
  const isEmbed = context === 'embed';

  const title: Record<string, unknown> = { rendered: post.title };
  if (isEdit) title.raw = post.title;

  const content: Record<string, unknown> = {
    rendered: post.content ?? '',
    protected: false,
  };
  if (isEdit) content.raw = post.content ?? '';

  if (isEmbed) {
    return {
      id: post.id,
      author: post.authorId,
      date: fmt(post.publishedAt ?? post.createdAt),
      parent: post.parentId ?? '',
    };
  }

  return {
    id: post.id,
    author: post.authorId,
    date: fmt(post.publishedAt ?? post.createdAt),
    date_gmt: fmt(post.publishedAtGmt ?? post.createdAtGmt),
    modified: fmt(post.updatedAt),
    modified_gmt: fmt(post.updatedAtGmt),
    slug: post.slug,
    title,
    content,
    parent: post.parentId ?? '',
  };
}

// ─── GET /api/navigations/[id]/revisions ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const { searchParams } = req.nextUrl;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const parent = await prisma.post.findFirst({ where: { id, type: 'WP_NAVIGATION' } });
  if (!parent) return errorJson('navigation not found', 404);

  const context = searchParams.get('context') ?? 'view';
  const perPage = Number(searchParams.get('per_page') ?? 10);
  if (perPage > 100) return errorJson('per_page must not exceed 100', 400);

  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const offset = Number(searchParams.get('offset') ?? 0);

  const where: Prisma.PostWhereInput = {
    parentId: id,
    type: 'REVISION',
    // Exclude autosaves: autosaves have meta key 'is_autosave'
    NOT: {
      meta: { some: { metaKey: 'is_autosave', metaValue: 'true' } },
    },
  };

  const orderbyParam = searchParams.get('orderby') ?? 'date';
  const orderParam = (searchParams.get('order') ?? 'desc') as 'asc' | 'desc';

  let orderBy: Prisma.PostOrderByWithRelationInput | undefined;
  switch (orderbyParam) {
    case 'date': orderBy = { createdAt: orderParam }; break;
    case 'id': orderBy = { createdAt: orderParam }; break;
    default: orderBy = { createdAt: orderParam };
  }

  const total = await prisma.post.count({ where });
  const skip = offset > 0 ? offset : (page - 1) * perPage;

  const revisions = await prisma.post.findMany({
    where,
    ...(orderBy ? { orderBy } : {}),
    skip,
    take: perPage,
  });

  const totalPages = Math.ceil(total / perPage);

  return Response.json({
    items: revisions.map((r) => serializeRevision(r, context)),
    total,
    total_pages: totalPages,
    page,
    per_page: perPage,
  });
}
