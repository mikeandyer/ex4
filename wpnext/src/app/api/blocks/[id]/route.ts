import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, canEditPost, errorJson } from '@/lib/auth';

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
  for (const m of post.meta) metaObj[m.metaKey] = m.metaValue;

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

// ─── GET /api/blocks/[id] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';
  const passwordParam = searchParams.get('password');

  const post = await prisma.post.findUnique({
    where: { id },
    include: { meta: true },
  });

  if (!post || post.type !== 'WP_BLOCK') return errorJson('block not found', 404);

  // Password-protected check
  if (post.password) {
    if (!canEditPost(auth.role, post.authorId, auth.userId)) {
      if (!passwordParam) return errorJson('password required', 403);
      if (passwordParam !== post.password) return errorJson('incorrect password', 403);
    }
  }

  return Response.json(serializeBlock(post, context));
}

// ─── PUT /api/blocks/[id] ───

export async function PUT(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const post = await prisma.post.findUnique({
    where: { id },
    include: { meta: true },
  });

  if (!post || post.type !== 'WP_BLOCK') return errorJson('block not found', 404);

  if (!canEditPost(auth.role, post.authorId, auth.userId)) {
    return errorJson('permission denied', 403);
  }

  const body = await req.json();
  const updateData: Record<string, unknown> = {};

  if (body.title !== undefined) updateData.title = body.title;
  if (body.content !== undefined) updateData.content = body.content;
  if (body.slug !== undefined) updateData.slug = body.slug;
  if (body.status !== undefined) updateData.status = body.status.toUpperCase();
  if (body.password !== undefined) updateData.password = body.password || null;

  if (body.status === 'publish' && post.status !== 'PUBLISH') {
    const now = new Date();
    updateData.publishedAt = now;
    updateData.publishedAtGmt = now;
  }

  await prisma.post.update({ where: { id }, data: updateData as any });

  if (body.meta !== undefined) {
    await prisma.postMeta.deleteMany({ where: { postId: id } });
    const metaEntries = Object.entries(body.meta as Record<string, string>);
    if (metaEntries.length > 0) {
      await prisma.postMeta.createMany({
        data: metaEntries.map(([key, value]) => ({
          postId: id,
          metaKey: key,
          metaValue: String(value),
        })),
      });
    }
  }

  const updated = await prisma.post.findUnique({
    where: { id },
    include: { meta: true },
  });

  return Response.json(serializeBlock(updated!, 'edit'));
}

// ─── DELETE /api/blocks/[id] ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const post = await prisma.post.findUnique({
    where: { id },
    include: { meta: true },
  });

  if (!post || post.type !== 'WP_BLOCK') return errorJson('block not found', 404);

  if (!canEditPost(auth.role, post.authorId, auth.userId)) {
    return errorJson('permission denied', 403);
  }

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force') === 'true';

  if (force) {
    const serialized = serializeBlock(post, 'view');
    await prisma.post.delete({ where: { id } });
    return Response.json(serialized);
  }

  const trashed = await prisma.post.update({
    where: { id },
    data: { status: 'TRASH' },
    include: { meta: true },
  });

  return Response.json(serializeBlock(trashed, 'view'));
}
