import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, errorJson } from '@/lib/auth';

function serializeCategory(term: any, meta: any[] = [], context = 'view') {
  const metaObj: Record<string, unknown> = {};
  for (const m of meta) {
    metaObj[m.metaKey] = m.metaValue;
  }

  if (context === 'embed') {
    return {
      id: term.id,
      name: term.name,
      slug: term.slug,
      taxonomy: 'category',
      link: `/category/${term.slug}`,
    };
  }

  return {
    id: term.id,
    name: term.name,
    slug: term.slug,
    taxonomy: 'category',
    parent: term.parentId ?? 0,
    count: term.count,
    link: `/category/${term.slug}`,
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
        taxonomy: 'CATEGORY',
        ...(excludeId ? { id: { not: excludeId } } : {}),
      },
    });
    if (!existing) return slug;
    attempt++;
    slug = `${base}-${attempt}`;
  }
}

// ─── GET /api/categories/{id} ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const { searchParams } = req.nextUrl;
  const auth = verifyToken(req);

  const context = searchParams.get('context') ?? 'view';

  // Context=edit requires auth + Editor+
  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);
  }

  const term = await prisma.term.findFirst({
    where: { id, taxonomy: 'CATEGORY' },
    include: { meta: true },
  });

  if (!term) return errorJson('category not found', 404);

  return Response.json(serializeCategory(term, term.meta, context));
}

// ─── POST /api/categories/{id} (update) ───

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const existing = await prisma.term.findFirst({
    where: { id, taxonomy: 'CATEGORY' },
  });
  if (!existing) return errorJson('category not found', 404);

  const body = await req.json();

  // Parent validation
  let parentId: string | null | undefined = undefined;
  if (body.parent !== undefined) {
    if (body.parent === 0 || body.parent === '0' || body.parent === null || body.parent === '') {
      parentId = null;
    } else {
      const parentStr = String(body.parent);
      // Cannot set parent to self
      if (parentStr === id) {
        return errorJson('category cannot be its own parent', 400);
      }
      const parentTerm = await prisma.term.findFirst({
        where: { id: parentStr, taxonomy: 'CATEGORY' },
      });
      if (!parentTerm) {
        return errorJson('parent category not found', 400);
      }
      parentId = parentTerm.id;
    }
  }

  // Slug handling
  let slug = existing.slug;
  if (body.slug !== undefined) {
    slug = await generateUniqueSlug(body.slug.toLowerCase(), id);
  }

  // Update the term
  const updated = await prisma.term.update({
    where: { id },
    data: {
      ...(body.name !== undefined ? { name: body.name } : {}),
      ...(body.slug !== undefined ? { slug } : {}),
      ...(body.description !== undefined ? { description: body.description } : {}),
      ...(parentId !== undefined ? { parentId } : {}),
    },
  });

  // Handle meta
  if (body.meta && typeof body.meta === 'object') {
    for (const [key, value] of Object.entries(body.meta)) {
      await prisma.termMeta.upsert({
        where: { termId_metaKey: { termId: id, metaKey: key } },
        update: { metaValue: String(value) },
        create: { termId: id, metaKey: key, metaValue: String(value) },
      });
    }
  }

  // Fetch meta for response
  const meta = await prisma.termMeta.findMany({ where: { termId: id } });

  return Response.json(serializeCategory(updated, meta, 'edit'));
}

// ─── PUT /api/categories/{id} (update alias) ───

export async function PUT(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  return POST(req, { params });
}

// ─── DELETE /api/categories/{id} ───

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
    return errorJson('categories do not support trashing', 400);
  }

  const existing = await prisma.term.findFirst({
    where: { id, taxonomy: 'CATEGORY' },
    include: { meta: true },
  });
  if (!existing) return errorJson('category not found', 404);

  const previous = serializeCategory(existing, existing.meta, 'edit');

  // Update children to remove parent reference
  await prisma.term.updateMany({
    where: { parentId: id, taxonomy: 'CATEGORY' },
    data: { parentId: null },
  });

  // Delete meta
  await prisma.termMeta.deleteMany({ where: { termId: id } });

  // Delete term relationships (post associations)
  await prisma.termRelationship.deleteMany({ where: { termId: id } });

  // Delete the term
  await prisma.term.delete({ where: { id } });

  return Response.json({ deleted: true, previous });
}
