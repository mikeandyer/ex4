import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, errorJson } from '@/lib/auth';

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

// ─── GET /api/navigations/[id] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';
  const auth = verifyToken(req);

  const post = await prisma.post.findFirst({ where: { id, type: 'WP_NAVIGATION' } });
  if (!post) return errorJson('navigation not found', 404);

  const status = post.status;

  // Visibility rules: check auth before leaking existence for non-public navigations
  if (status === 'PUBLISH') {
    // Public — no auth needed
  } else if (status === 'PRIVATE') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isEditorOrAbove(auth.role)) return errorJson('navigation not found', 404);
  } else if (status === 'DRAFT' || status === 'PENDING' || status === 'TRASH') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isEditorOrAbove(auth.role) && post.authorId !== auth.userId) {
      return errorJson('permission denied', 403);
    }
  } else {
    return errorJson('navigation not found', 404);
  }

  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);
  }

  return Response.json(serializeNavigation(post, context));
}

// ─── POST /api/navigations/[id] (update) ───

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const post = await prisma.post.findFirst({ where: { id, type: 'WP_NAVIGATION' } });
  if (!post) return errorJson('navigation not found', 404);

  const body = await req.json();
  const updateData: Record<string, unknown> = {};

  if (body.title !== undefined) updateData.title = body.title;
  if (body.content !== undefined) updateData.content = body.content;
  if (body.status !== undefined) updateData.status = body.status.toUpperCase();
  if (body.slug !== undefined) {
    updateData.slug = await generateUniqueNavigationSlug(body.slug, id);
  }

  if (body.status === 'publish' && post.status !== 'PUBLISH') {
    const now = new Date();
    updateData.publishedAt = now;
    updateData.publishedAtGmt = now;
  }

  const updated = await prisma.post.update({
    where: { id },
    data: updateData as any,
  });

  return Response.json(serializeNavigation(updated, 'edit'));
}

export async function PUT(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  return POST(req, { params });
}

// ─── DELETE /api/navigations/[id] ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const post = await prisma.post.findFirst({ where: { id, type: 'WP_NAVIGATION' } });
  if (!post) return errorJson('navigation not found', 404);

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force') === 'true';

  if (force) {
    const serialized = serializeNavigation(post, 'view');
    await prisma.post.delete({ where: { id } });
    return Response.json({ deleted: true, previous: serialized });
  }

  const trashed = await prisma.post.update({
    where: { id },
    data: { status: 'TRASH' },
  });

  return Response.json(serializeNavigation(trashed, 'view'));
}
