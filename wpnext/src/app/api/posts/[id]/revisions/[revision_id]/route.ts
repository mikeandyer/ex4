import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, canEditPost, errorJson } from '@/lib/auth';

function serializeRevision(
  post: {
    id: string;
    title: string;
    slug: string;
    content: string | null;
    excerpt: string | null;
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

  const excerpt: Record<string, unknown> = { rendered: post.excerpt ?? '' };
  if (isEdit) excerpt.raw = post.excerpt ?? '';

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
    excerpt,
  };

  if (context === 'embed') {
    return { id: base.id, author: base.author, date: base.date, parent: base.parent, slug: base.slug };
  }

  return base;
}

// ─── GET /api/posts/[id]/revisions/[revision_id] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string; revision_id: string }> },
) {
  const { id, revision_id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const post = await prisma.post.findUnique({ where: { id } });
  if (!post || post.type !== 'POST') return errorJson('post not found', 404);

  if (!canEditPost(auth.role, post.authorId, auth.userId)) {
    return errorJson('permission denied', 403);
  }

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  const revision = await prisma.post.findFirst({
    where: { id: revision_id, parentId: id, type: 'REVISION' },
    include: { meta: true },
  });

  if (!revision) return errorJson('revision not found', 404);

  return Response.json(serializeRevision(revision, context));
}

// ─── DELETE /api/posts/[id]/revisions/[revision_id] ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ id: string; revision_id: string }> },
) {
  const { id, revision_id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const post = await prisma.post.findUnique({ where: { id } });
  if (!post || post.type !== 'POST') return errorJson('post not found', 404);

  if (!canEditPost(auth.role, post.authorId, auth.userId)) {
    return errorJson('permission denied', 403);
  }

  const revision = await prisma.post.findFirst({
    where: { id: revision_id, parentId: id, type: 'REVISION' },
    include: { meta: true },
  });

  if (!revision) return errorJson('revision not found', 404);

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force') === 'true';

  if (!force) return errorJson('revisions do not support trashing', 501);

  const serialized = serializeRevision(revision, 'view');
  await prisma.post.delete({ where: { id: revision_id } });

  return Response.json(serialized);
}
