import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isAdministrator, errorJson } from '@/lib/auth';

function serializeNavMenu(term: any, meta: any[] = []) {
  const autoAddMeta = meta.find((m: any) => m.metaKey === 'auto_add');
  const locationsMeta = meta.find((m: any) => m.metaKey === 'menu_locations');

  const auto_add = autoAddMeta ? autoAddMeta.metaValue === 'true' : false;
  const locations: string[] = locationsMeta
    ? JSON.parse(locationsMeta.metaValue ?? '[]')
    : [];

  const metaObj: Record<string, unknown> = {};
  for (const m of meta) {
    if (m.metaKey !== 'auto_add' && m.metaKey !== 'menu_locations') {
      metaObj[m.metaKey] = m.metaValue;
    }
  }

  return {
    id: term.id,
    name: term.name,
    slug: term.slug,
    description: term.description ?? '',
    auto_add,
    locations,
    meta: metaObj,
  };
}

async function generateUniqueNavMenuSlug(base: string, excludeId?: string): Promise<string> {
  let slug = base;
  let attempt = 1;

  while (true) {
    const existing = await prisma.term.findFirst({
      where: {
        slug,
        taxonomy: 'NAV_MENU',
        ...(excludeId ? { id: { not: excludeId } } : {}),
      },
    });
    if (!existing) return slug;
    attempt++;
    slug = `${base}-${attempt}`;
  }
}

// ─── GET /api/nav-menus/[id] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const term = await prisma.term.findFirst({
    where: { id, taxonomy: 'NAV_MENU' },
    include: { meta: true },
  });

  if (!term) return errorJson('nav menu not found', 404);

  return Response.json(serializeNavMenu(term, term.meta));
}

// ─── POST /api/nav-menus/[id] (update) ───

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const existing = await prisma.term.findFirst({
    where: { id, taxonomy: 'NAV_MENU' },
  });
  if (!existing) return errorJson('nav menu not found', 404);

  const body = await req.json();

  let slug = existing.slug;
  if (body.slug !== undefined) {
    slug = await generateUniqueNavMenuSlug(body.slug.toLowerCase(), id);
  } else if (body.name !== undefined) {
    // Auto-generate slug from new name only if no slug explicitly provided
  }

  const updated = await prisma.term.update({
    where: { id },
    data: {
      ...(body.name !== undefined ? { name: body.name } : {}),
      ...(body.slug !== undefined ? { slug } : {}),
      ...(body.description !== undefined ? { description: body.description } : {}),
    },
  });

  if (body.auto_add !== undefined) {
    await prisma.termMeta.upsert({
      where: { termId_metaKey: { termId: id, metaKey: 'auto_add' } },
      update: { metaValue: String(body.auto_add) },
      create: { termId: id, metaKey: 'auto_add', metaValue: String(body.auto_add) },
    });
  }

  if (body.locations !== undefined && Array.isArray(body.locations)) {
    await prisma.termMeta.upsert({
      where: { termId_metaKey: { termId: id, metaKey: 'menu_locations' } },
      update: { metaValue: JSON.stringify(body.locations) },
      create: { termId: id, metaKey: 'menu_locations', metaValue: JSON.stringify(body.locations) },
    });
  }

  if (body.meta && typeof body.meta === 'object') {
    for (const [key, value] of Object.entries(body.meta)) {
      await prisma.termMeta.upsert({
        where: { termId_metaKey: { termId: id, metaKey: key } },
        update: { metaValue: String(value) },
        create: { termId: id, metaKey: key, metaValue: String(value) },
      });
    }
  }

  const meta = await prisma.termMeta.findMany({ where: { termId: id } });

  return Response.json(serializeNavMenu(updated, meta));
}

export async function PUT(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  return POST(req, { params });
}

// ─── DELETE /api/nav-menus/[id] ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force');

  if (force !== 'true') {
    return errorJson('nav menus do not support trashing', 400);
  }

  const existing = await prisma.term.findFirst({
    where: { id, taxonomy: 'NAV_MENU' },
    include: { meta: true },
  });
  if (!existing) return errorJson('nav menu not found', 404);

  const previous = serializeNavMenu(existing, existing.meta);

  await prisma.termMeta.deleteMany({ where: { termId: id } });
  await prisma.termRelationship.deleteMany({ where: { termId: id } });
  await prisma.term.delete({ where: { id } });

  return Response.json({ deleted: true, previous });
}
