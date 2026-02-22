import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isAdministrator, errorJson } from '@/lib/auth';
import { Prisma } from '@/generated/prisma/client';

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

// ─── GET /api/nav-menus ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const perPage = Number(searchParams.get('per_page') ?? 10);
  if (perPage > 100) return errorJson('per_page must not exceed 100', 400);

  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const offset = Number(searchParams.get('offset') ?? 0);

  const where: Prisma.TermWhereInput = { taxonomy: 'NAV_MENU' };

  const search = searchParams.get('search');
  if (search) {
    where.name = { contains: search, mode: 'insensitive' };
  }

  const includeParam = searchParams.get('include');
  if (includeParam) {
    where.id = { in: includeParam.split(',').filter(Boolean) };
  }

  const excludeParam = searchParams.get('exclude');
  if (excludeParam) {
    where.id = { notIn: excludeParam.split(',').filter(Boolean) };
  }

  const slugParam = searchParams.get('slug');
  if (slugParam) {
    where.slug = { in: slugParam.split(',').filter(Boolean) };
  }

  const orderbyParam = searchParams.get('orderby') ?? 'name';
  const orderParam = (searchParams.get('order') ?? 'asc') as 'asc' | 'desc';

  let orderBy: Prisma.TermOrderByWithRelationInput | undefined;
  switch (orderbyParam) {
    case 'name': orderBy = { name: orderParam }; break;
    case 'id': orderBy = { name: orderParam }; break;
    case 'slug': orderBy = { slug: orderParam }; break;
    default: orderBy = { name: orderParam };
  }

  const total = await prisma.term.count({ where });
  const skip = offset > 0 ? offset : (page - 1) * perPage;

  const terms = await prisma.term.findMany({
    where,
    include: { meta: true },
    ...(orderBy ? { orderBy } : {}),
    skip,
    take: perPage,
  });

  const totalPages = Math.ceil(total / perPage);

  return Response.json({
    items: terms.map((t) => serializeNavMenu(t, t.meta)),
    total,
    total_pages: totalPages,
    page,
    per_page: perPage,
  });
}

// ─── POST /api/nav-menus ───

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const body = await req.json();

  if (!body.name || body.name.trim() === '') {
    return errorJson('name is required', 400);
  }

  const baseSlug = body.slug
    ? body.slug.toLowerCase()
    : body.name.toLowerCase().replace(/\s+/g, '-');
  const slug = await generateUniqueNavMenuSlug(baseSlug);

  const term = await prisma.term.create({
    data: {
      name: body.name,
      slug,
      taxonomy: 'NAV_MENU',
      description: body.description ?? null,
      count: 0,
    },
  });

  // Handle auto_add
  if (body.auto_add !== undefined) {
    await prisma.termMeta.upsert({
      where: { termId_metaKey: { termId: term.id, metaKey: 'auto_add' } },
      update: { metaValue: String(body.auto_add) },
      create: { termId: term.id, metaKey: 'auto_add', metaValue: String(body.auto_add) },
    });
  }

  // Handle locations
  if (body.locations !== undefined && Array.isArray(body.locations)) {
    await prisma.termMeta.upsert({
      where: { termId_metaKey: { termId: term.id, metaKey: 'menu_locations' } },
      update: { metaValue: JSON.stringify(body.locations) },
      create: { termId: term.id, metaKey: 'menu_locations', metaValue: JSON.stringify(body.locations) },
    });
  }

  // Handle other meta
  if (body.meta && typeof body.meta === 'object') {
    for (const [key, value] of Object.entries(body.meta)) {
      await prisma.termMeta.upsert({
        where: { termId_metaKey: { termId: term.id, metaKey: key } },
        update: { metaValue: String(value) },
        create: { termId: term.id, metaKey: key, metaValue: String(value) },
      });
    }
  }

  const meta = await prisma.termMeta.findMany({ where: { termId: term.id } });

  return Response.json(serializeNavMenu(term, meta), { status: 201 });
}
