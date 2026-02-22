import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isAdministrator, errorJson } from '@/lib/auth';

const fmt = (d: Date) => d.toISOString().slice(0, 19);

function getMetaValue(meta: any[], key: string): string {
  const m = meta.find((m: any) => m.metaKey === key);
  return m?.metaValue ?? '';
}

function serializeNavMenuItem(post: any, meta: any[] = [], termRelationships: any[] = [], context = 'view') {
  const classes = getMetaValue(meta, '_menu_item_classes');
  let classList: string[] = [];
  try {
    classList = classes ? JSON.parse(classes) : [];
  } catch {
    classList = classes ? classes.split(' ').filter(Boolean) : [];
  }

  const menuRel = termRelationships.find((tr: any) => tr.term?.taxonomy === 'NAV_MENU');
  const menus = menuRel?.termId ?? '';

  const title: Record<string, unknown> = { rendered: post.title };
  if (context === 'edit') title.raw = post.title;

  return {
    id: post.id,
    title,
    url: getMetaValue(meta, '_menu_item_url'),
    type: getMetaValue(meta, '_menu_item_type') || 'custom',
    status: post.status.toLowerCase(),
    attr_title: getMetaValue(meta, '_menu_item_attr-title'),
    description: post.excerpt ?? '',
    object: getMetaValue(meta, '_menu_item_object'),
    object_id: getMetaValue(meta, '_menu_item_object_id'),
    parent: getMetaValue(meta, '_menu_item_menu_item_parent') || post.parentId || '0',
    menu_order: post.menuOrder,
    target: getMetaValue(meta, '_menu_item_target'),
    class_list: classList,
    classes: classList,
    meta: {},
    menus,
  };
}

// ─── GET /api/nav-menu-items/[id] ───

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

  const post = await prisma.post.findFirst({
    where: { id, type: 'NAV_MENU_ITEM' },
    include: {
      meta: true,
      termRelationships: { include: { term: true } },
    },
  });

  if (!post) return errorJson('menu item not found', 404);

  return Response.json(serializeNavMenuItem(post, post.meta, post.termRelationships, context));
}

// ─── POST /api/nav-menu-items/[id] (update) ───

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const existing = await prisma.post.findFirst({
    where: { id, type: 'NAV_MENU_ITEM' },
    include: { meta: true, termRelationships: { include: { term: true } } },
  });
  if (!existing) return errorJson('menu item not found', 404);

  const body = await req.json();
  const updateData: Record<string, unknown> = {};

  if (body.title !== undefined) updateData.title = body.title;
  if (body.description !== undefined) updateData.excerpt = body.description;
  if (body.menu_order !== undefined) updateData.menuOrder = body.menu_order;
  if (body.parent !== undefined) {
    const isZero = body.parent === 0 || body.parent === '0';
    updateData.parentId = isZero ? null : body.parent;
  }
  if (body.status !== undefined) updateData.status = body.status.toUpperCase();

  if (Object.keys(updateData).length > 0) {
    await prisma.post.update({ where: { id }, data: updateData as any });
  }

  // Update meta fields
  const metaUpdates: Record<string, string> = {};
  if (body.type !== undefined) metaUpdates['_menu_item_type'] = body.type;
  if (body.url !== undefined) metaUpdates['_menu_item_url'] = body.url;
  if (body.object !== undefined) metaUpdates['_menu_item_object'] = body.object;
  if (body.object_id !== undefined) metaUpdates['_menu_item_object_id'] = body.object_id;
  if (body.target !== undefined) metaUpdates['_menu_item_target'] = body.target;
  if (body.attr_title !== undefined) metaUpdates['_menu_item_attr-title'] = body.attr_title;
  if (body.parent !== undefined) {
    const isZero = body.parent === 0 || body.parent === '0';
    metaUpdates['_menu_item_menu_item_parent'] = isZero ? '0' : String(body.parent);
  }

  if (body.classes !== undefined) {
    const classesValue = Array.isArray(body.classes)
      ? JSON.stringify(body.classes)
      : JSON.stringify(body.classes.split(' ').filter(Boolean));
    metaUpdates['_menu_item_classes'] = classesValue;
  }

  for (const [key, value] of Object.entries(metaUpdates)) {
    await prisma.postMeta.upsert({
      where: { postId_metaKey: { postId: id, metaKey: key } },
      update: { metaValue: value },
      create: { postId: id, metaKey: key, metaValue: value },
    });
  }

  // Update menu relationship if menus changed
  if (body.menus !== undefined) {
    const oldMenuRel = existing.termRelationships.find((tr: any) => tr.term?.taxonomy === 'NAV_MENU');
    if (oldMenuRel) {
      await prisma.termRelationship.delete({
        where: { postId_termId: { postId: id, termId: oldMenuRel.termId } },
      });
      await prisma.term.update({
        where: { id: oldMenuRel.termId },
        data: { count: { decrement: 1 } },
      });
    }
    const newMenuTerm = await prisma.term.findFirst({
      where: { id: body.menus, taxonomy: 'NAV_MENU' },
    });
    if (newMenuTerm) {
      await prisma.termRelationship.create({
        data: { postId: id, termId: body.menus },
      });
      await prisma.term.update({
        where: { id: body.menus },
        data: { count: { increment: 1 } },
      });
    }
  }

  const updated = await prisma.post.findUnique({
    where: { id },
    include: { meta: true, termRelationships: { include: { term: true } } },
  });

  return Response.json(serializeNavMenuItem(updated!, updated!.meta, updated!.termRelationships));
}

export async function PUT(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  return POST(req, { params });
}

// ─── DELETE /api/nav-menu-items/[id] ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force') === 'true';

  const post = await prisma.post.findFirst({
    where: { id, type: 'NAV_MENU_ITEM' },
    include: { meta: true, termRelationships: { include: { term: true } } },
  });
  if (!post) return errorJson('menu item not found', 404);

  if (!force) {
    return errorJson('menu items do not support trashing', 400);
  }

  const serialized = serializeNavMenuItem(post, post.meta, post.termRelationships);
  await prisma.post.delete({ where: { id } });
  return Response.json({ deleted: true, previous: serialized });
}
