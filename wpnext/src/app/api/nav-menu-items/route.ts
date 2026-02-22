import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isAdministrator, errorJson } from '@/lib/auth';
import { Prisma } from '@/generated/prisma/client';

const fmt = (d: Date) => d.toISOString().slice(0, 19);

function getMetaValue(meta: any[], key: string): string {
  const m = meta.find((m: any) => m.metaKey === key);
  return m?.metaValue ?? '';
}

function serializeNavMenuItem(post: any, meta: any[] = [], termRelationships: any[] = []) {
  const classes = getMetaValue(meta, '_menu_item_classes');
  let classList: string[] = [];
  try {
    classList = classes ? JSON.parse(classes) : [];
  } catch {
    classList = classes ? classes.split(' ').filter(Boolean) : [];
  }

  // Get the NAV_MENU term this item belongs to
  const menuRel = termRelationships.find((tr: any) => tr.term?.taxonomy === 'NAV_MENU');
  const menus = menuRel?.termId ?? '';

  return {
    id: post.id,
    title: { rendered: post.title },
    url: getMetaValue(meta, '_menu_item_url'),
    type: getMetaValue(meta, '_menu_item_type') || 'custom',
    type_label: (getMetaValue(meta, '_menu_item_type') || 'custom') === 'custom' ? 'Custom Link' : (getMetaValue(meta, '_menu_item_type') || 'custom') === 'post_type' ? 'Post' : 'Taxonomy',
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

// ─── GET /api/nav-menu-items ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const perPage = Number(searchParams.get('per_page') ?? 10);
  if (perPage > 100) return errorJson('per_page must not exceed 100', 400);

  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const offset = Number(searchParams.get('offset') ?? 0);

  const where: Prisma.PostWhereInput = { type: 'NAV_MENU_ITEM' };

  const statusParam = searchParams.get('status');
  if (statusParam) {
    where.status = statusParam.toUpperCase() as any;
  } else {
    where.status = 'PUBLISH';
  }

  const menuParam = searchParams.get('menus');
  if (menuParam) {
    where.termRelationships = {
      some: { termId: menuParam, term: { taxonomy: 'NAV_MENU' } },
    };
  }

  const orderbyParam = searchParams.get('orderby') ?? 'menu_order';
  const orderParam = (searchParams.get('order') ?? 'asc') as 'asc' | 'desc';

  let orderBy: Prisma.PostOrderByWithRelationInput | undefined;
  switch (orderbyParam) {
    case 'menu_order': orderBy = { menuOrder: orderParam }; break;
    case 'id': orderBy = { createdAt: orderParam }; break;
    case 'date': orderBy = { publishedAt: { sort: orderParam, nulls: 'last' } }; break;
    default: orderBy = { menuOrder: orderParam };
  }

  const total = await prisma.post.count({ where });
  const skip = offset > 0 ? offset : (page - 1) * perPage;

  const posts = await prisma.post.findMany({
    where,
    include: {
      meta: true,
      termRelationships: { include: { term: true } },
    },
    ...(orderBy ? { orderBy } : {}),
    skip,
    take: perPage,
  });

  const totalPages = Math.ceil(total / perPage);

  return Response.json({
    items: posts.map((p) => serializeNavMenuItem(p, p.meta, p.termRelationships)),
    total,
    total_pages: totalPages,
    page,
    per_page: perPage,
  });
}

// ─── POST /api/nav-menu-items ───

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const body = await req.json();

  if (!body.type) return errorJson('type is required', 400);
  if (!body.menus) return errorJson('menus is required', 400);

  if (body.type === 'custom') {
    if (!body.url) return errorJson('url is required for custom type', 400);
    if (!body.title) return errorJson('title is required for custom type', 400);
  }

  if (body.type === 'post_type') {
    if (!body.object) return errorJson('object is required for post_type type', 400);
    if (!body.object_id) return errorJson('object_id is required for post_type type', 400);
  }

  if (body.type === 'taxonomy') {
    if (!body.object) return errorJson('object is required for taxonomy type', 400);
    if (!body.object_id) return errorJson('object_id is required for taxonomy type', 400);
  }

  const now = new Date();
  const title = body.title ?? '';
  const slug = `nav-menu-item-${Date.now()}`;

  const post = await prisma.post.create({
    data: {
      authorId: auth.userId,
      title,
      slug,
      excerpt: body.description ?? null,
      status: 'PUBLISH',
      type: 'NAV_MENU_ITEM',
      menuOrder: body.menu_order ?? 0,
      parentId: body.parent ?? null,
      publishedAt: now,
      publishedAtGmt: now,
      createdAt: now,
      createdAtGmt: now,
    },
  });

  // Store meta fields
  const metaFields: Record<string, string> = {
    '_menu_item_type': body.type,
    '_menu_item_url': body.url ?? '',
    '_menu_item_object': body.object ?? '',
    '_menu_item_object_id': body.object_id ?? '',
    '_menu_item_target': body.target ?? '',
    '_menu_item_attr-title': body.attr_title ?? '',
    '_menu_item_description': body.description ?? '',
    '_menu_item_menu_item_parent': body.parent ?? '0',
  };

  if (body.classes !== undefined) {
    const classesValue = Array.isArray(body.classes)
      ? JSON.stringify(body.classes)
      : JSON.stringify(body.classes.split(' ').filter(Boolean));
    metaFields['_menu_item_classes'] = classesValue;
  }

  for (const [key, value] of Object.entries(metaFields)) {
    await prisma.postMeta.create({
      data: { postId: post.id, metaKey: key, metaValue: value },
    });
  }

  // Link to menu via term relationship
  const menuId = body.menus;
  const menuTerm = await prisma.term.findFirst({
    where: { id: menuId, taxonomy: 'NAV_MENU' },
  });
  if (menuTerm) {
    await prisma.termRelationship.create({
      data: { postId: post.id, termId: menuId },
    });
    // Increment menu item count
    await prisma.term.update({
      where: { id: menuId },
      data: { count: { increment: 1 } },
    });
  }

  // Re-fetch with relations
  const created = await prisma.post.findUnique({
    where: { id: post.id },
    include: {
      meta: true,
      termRelationships: { include: { term: true } },
    },
  });

  return Response.json(serializeNavMenuItem(created!, created!.meta, created!.termRelationships), { status: 201 });
}
