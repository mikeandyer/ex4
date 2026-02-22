import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, errorJson } from '@/lib/auth';

function serializeTag(term: any, meta: any[] = [], context = 'view') {
  const metaObj: Record<string, unknown> = {};
  for (const m of meta) {
    metaObj[m.metaKey] = m.metaValue;
  }

  const base = {
    id: term.id,
    name: term.name,
    slug: term.slug,
    taxonomy: 'post_tag',
    count: term.count,
    link: `/tag/${term.slug}`,
  };

  if (context === 'embed') {
    const { count: _count, ...embedBase } = base;
    return embedBase;
  }

  return {
    ...base,
    description: term.description ?? '',
    meta: metaObj,
  };
}

async function generateUniqueSlug(base: string, excludeId?: string): Promise<string> {
  let slug = base;
  let attempt = 1;

  while (true) {
    const existing = await prisma.term.findFirst({
      where: {
        slug,
        taxonomy: 'TAG',
        ...(excludeId ? { id: { not: excludeId } } : {}),
      },
    });
    if (!existing) return slug;
    attempt++;
    slug = `${base}-${attempt}`;
  }
}

// ─── GET /api/tags/{id} ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const { searchParams } = req.nextUrl;
  const auth = verifyToken(req);

  const context = searchParams.get('context') ?? 'view';

  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);
  }

  const term = await prisma.term.findFirst({
    where: { id, taxonomy: 'TAG' },
    include: { meta: true },
  });

  if (!term) return errorJson('tag not found', 404);

  return Response.json(serializeTag(term, term.meta, context));
}

// ─── POST /api/tags/{id} (update) ───

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const existing = await prisma.term.findFirst({
    where: { id, taxonomy: 'TAG' },
  });
  if (!existing) return errorJson('tag not found', 404);

  const body = await req.json();

  let slug = existing.slug;
  if (body.slug !== undefined) {
    slug = await generateUniqueSlug(body.slug.toLowerCase(), id);
  }

  const updated = await prisma.term.update({
    where: { id },
    data: {
      ...(body.name !== undefined ? { name: body.name } : {}),
      ...(body.slug !== undefined ? { slug } : {}),
      ...(body.description !== undefined ? { description: body.description } : {}),
    },
  });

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

  return Response.json(serializeTag(updated, meta, 'edit'));
}

export async function PUT(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  return POST(req, { params });
}

// ─── DELETE /api/tags/{id} ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force');

  if (force !== 'true') {
    return errorJson('tags do not support trashing', 400);
  }

  const existing = await prisma.term.findFirst({
    where: { id, taxonomy: 'TAG' },
    include: { meta: true },
  });
  if (!existing) return errorJson('tag not found', 404);

  const previous = serializeTag(existing, existing.meta, 'edit');

  await prisma.termMeta.deleteMany({ where: { termId: id } });
  await prisma.termRelationship.deleteMany({ where: { termId: id } });
  await prisma.term.delete({ where: { id } });

  return Response.json({ deleted: true, previous });
}
