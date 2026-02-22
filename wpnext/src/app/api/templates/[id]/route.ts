import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isAdministrator, errorJson } from '@/lib/auth';
import { findTemplateById, serializeTemplate, type PostWithMeta } from '../route';

// ─── GET /api/templates/[id] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<Record<string, string>> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  const post = await findTemplateById(id);
  if (!post) return errorJson('template not found', 404);

  return Response.json(serializeTemplate(post, context));
}

// ─── POST /api/templates/[id] ───

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<Record<string, string>> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const post = await findTemplateById(id);
  if (!post) return errorJson('template not found', 404);

  const body = await req.json();
  const updateData: Record<string, unknown> = {};

  if (body.title !== undefined) updateData['title'] = body.title;
  if (body.content !== undefined) updateData['content'] = body.content;
  if (body.description !== undefined) updateData['excerpt'] = body.description;
  if (body.status !== undefined) updateData['status'] = body.status.toUpperCase();

  const updated = await prisma.post.update({
    where: { id: post.id },
    data: updateData as any,
    include: { meta: true },
  });

  return Response.json(serializeTemplate(updated as PostWithMeta, 'edit'));
}

// ─── DELETE /api/templates/[id] ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<Record<string, string>> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const post = await findTemplateById(id);
  if (!post) return errorJson('template not found', 404);

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force') === 'true';

  if (force) {
    await prisma.postMeta.deleteMany({ where: { postId: post.id } });
    await prisma.post.delete({ where: { id: post.id } });

    const metaMap = new Map(post.meta.map((m) => [m.metaKey, m.metaValue]));
    const compoundId = metaMap.get('_wp_template_id') ?? post.id;

    return Response.json({
      id: compoundId,
      slug: post.slug,
      deleted: true,
    });
  }

  const trashed = await prisma.post.update({
    where: { id: post.id },
    data: { status: 'TRASH' as any },
    include: { meta: true },
  });

  return Response.json(serializeTemplate(trashed as PostWithMeta, 'edit'));
}
