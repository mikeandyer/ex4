import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isAdministrator, errorJson } from '@/lib/auth';

const fmt = (d: Date) => d.toISOString().slice(0, 19);

function serializeAutosave(post: any, context = 'view') {
  const isEdit = context === 'edit';

  const title: Record<string, unknown> = { rendered: post.title };
  if (isEdit) title.raw = post.title;

  return {
    id: post.id,
    author: post.authorId,
    date: fmt(post.publishedAt ?? post.createdAt),
    date_gmt: fmt(post.publishedAtGmt ?? post.createdAtGmt),
    modified: fmt(post.updatedAt),
    modified_gmt: fmt(post.updatedAtGmt),
    slug: post.slug,
    title,
    parent: post.parentId ?? '',
  };
}

// ─── GET /api/nav-menu-items/[id]/autosaves ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const parent = await prisma.post.findFirst({ where: { id, type: 'NAV_MENU_ITEM' } });
  if (!parent) return errorJson('nav menu item not found', 404);

  const autosaves = await prisma.post.findMany({
    where: {
      parentId: id,
      type: 'REVISION',
      meta: { some: { metaKey: 'is_autosave', metaValue: 'true' } },
    },
    orderBy: { createdAt: 'desc' },
  });

  return Response.json(autosaves.map((a) => serializeAutosave(a, context)));
}

// ─── POST /api/nav-menu-items/[id]/autosaves ───

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const parent = await prisma.post.findFirst({ where: { id, type: 'NAV_MENU_ITEM' } });
  if (!parent) return errorJson('nav menu item not found', 404);

  const body = await req.json();
  const now = new Date();

  const existingAutosave = await prisma.post.findFirst({
    where: {
      parentId: id,
      authorId: auth.userId,
      type: 'REVISION',
      meta: { some: { metaKey: 'is_autosave', metaValue: 'true' } },
    },
  });

  const title = body.title ?? parent.title;
  const slug = `nav-menu-item-${parent.id}-autosave-v1`;

  let autosave;

  if (existingAutosave) {
    autosave = await prisma.post.update({
      where: { id: existingAutosave.id },
      data: {
        title,
        updatedAt: now,
        updatedAtGmt: now,
      },
    });
  } else {
    autosave = await prisma.post.create({
      data: {
        authorId: auth.userId,
        title,
        slug,
        status: 'INHERIT',
        type: 'REVISION',
        parentId: id,
        createdAt: now,
        createdAtGmt: now,
      },
    });

    await prisma.postMeta.create({
      data: {
        postId: autosave.id,
        metaKey: 'is_autosave',
        metaValue: 'true',
      },
    });
  }

  return Response.json(serializeAutosave(autosave, 'edit'), { status: 200 });
}
