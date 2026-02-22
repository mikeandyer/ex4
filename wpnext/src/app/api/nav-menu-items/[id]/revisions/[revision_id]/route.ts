import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isAdministrator, errorJson } from '@/lib/auth';

const fmt = (d: Date) => d.toISOString().slice(0, 19);

function serializeRevision(post: any, context = 'view') {
  const isEdit = context === 'edit';
  const isEmbed = context === 'embed';

  const title: Record<string, unknown> = { rendered: post.title };
  if (isEdit) title.raw = post.title;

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
    guid: { rendered: post.guid ?? `/?p=${post.id}` },
    modified: fmt(post.updatedAt),
    modified_gmt: fmt(post.updatedAtGmt),
    slug: post.slug,
    title,
    parent: post.parentId ?? '',
  };
}

// ─── GET /api/nav-menu-items/[id]/revisions/[revision_id] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string; revision_id: string }> },
) {
  const { id, revision_id } = await params;
  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const parent = await prisma.post.findFirst({ where: { id, type: 'NAV_MENU_ITEM' } });
  if (!parent) return errorJson('menu item not found', 404);

  const revision = await prisma.post.findFirst({
    where: { id: revision_id, parentId: id, type: 'REVISION' },
  });
  if (!revision) return errorJson('revision not found', 404);

  return Response.json(serializeRevision(revision, context));
}

// ─── DELETE /api/nav-menu-items/[id]/revisions/[revision_id] ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ id: string; revision_id: string }> },
) {
  const { id, revision_id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force');
  if (force !== 'true') return errorJson('revisions do not support trashing', 400);

  const parent = await prisma.post.findFirst({ where: { id, type: 'NAV_MENU_ITEM' } });
  if (!parent) return errorJson('menu item not found', 404);

  const revision = await prisma.post.findFirst({
    where: { id: revision_id, parentId: id, type: 'REVISION' },
  });
  if (!revision) return errorJson('revision not found', 404);

  const serialized = serializeRevision(revision, 'view');
  await prisma.post.delete({ where: { id: revision_id } });

  return Response.json(serialized);
}
