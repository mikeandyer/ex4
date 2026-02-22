import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, canEditPost, errorJson } from '@/lib/auth';

function serializeRevision(
  post: {
    id: string;
    title: string;
    slug: string;
    content: string | null;
    excerpt?: string | null;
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

  return {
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
}

// ─── GET /api/pages/[id]/autosaves ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const page = await prisma.post.findUnique({ where: { id } });
  if (!page || page.type !== 'PAGE') return errorJson('page not found', 404);

  if (!canEditPost(auth.role, page.authorId, auth.userId)) {
    return errorJson('permission denied', 403);
  }

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  const autosaves = await prisma.post.findMany({
    where: {
      parentId: id,
      type: 'REVISION',
      slug: { endsWith: '-autosave' },
    },
    include: { meta: true },
    orderBy: { createdAt: 'desc' },
    take: 1,
  });

  return Response.json(autosaves.map((r) => serializeRevision(r, context)));
}

// ─── POST /api/pages/[id]/autosaves ───
// Creates a new autosave for a page, replacing any existing autosave by the same user

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const page = await prisma.post.findUnique({ where: { id } });
  if (!page || page.type !== 'PAGE') return errorJson('page not found', 404);

  if (!canEditPost(auth.role, page.authorId, auth.userId)) {
    return errorJson('permission denied', 403);
  }

  const body = await req.json();
  const now = new Date();

  // Delete existing autosave by this user for this page (overwrite behavior)
  await prisma.post.deleteMany({
    where: {
      parentId: id,
      authorId: auth.userId,
      type: 'REVISION',
      slug: { endsWith: '-autosave' },
    },
  });

  const revision = await prisma.post.create({
    data: {
      authorId: auth.userId,
      parentId: id,
      title: body.title ?? page.title,
      slug: (body.title ?? page.title).toLowerCase().replace(/\s+/g, '-') + '-autosave',
      content: body.content ?? page.content,
      excerpt: body.excerpt ?? page.excerpt,
      status: 'INHERIT' as any,
      type: 'REVISION',
      publishedAt: now,
      publishedAtGmt: now,
      createdAt: now,
      createdAtGmt: now,
    },
    include: { meta: true },
  });

  return Response.json(serializeRevision(revision, 'edit'), { status: 201 });
}
