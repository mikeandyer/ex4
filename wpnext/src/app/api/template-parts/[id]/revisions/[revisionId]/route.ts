import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isAdministrator, errorJson } from '@/lib/auth';
import { findTemplatePartById } from '../../../route';
import { serializePartRevision } from '../route';

// ─── GET /api/template-parts/[id]/revisions/[revisionId] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<Record<string, string>> },
) {
  const { id, revisionId } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  const parent = await findTemplatePartById(id);
  if (!parent) return errorJson('template part not found', 404);

  const revision = await prisma.post.findFirst({
    where: { id: revisionId, parentId: parent.id, type: 'REVISION' as any },
  });
  if (!revision) return errorJson('revision not found', 404);

  return Response.json(serializePartRevision(revision as any, parent, context));
}

// ─── DELETE /api/template-parts/[id]/revisions/[revisionId] ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<Record<string, string>> },
) {
  const { id, revisionId } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force');
  if (force !== 'true') {
    return errorJson('revisions do not support trashing', 400);
  }

  const parent = await findTemplatePartById(id);
  if (!parent) return errorJson('template part not found', 404);

  const revision = await prisma.post.findFirst({
    where: { id: revisionId, parentId: parent.id, type: 'REVISION' as any },
  });
  if (!revision) return errorJson('revision not found', 404);

  await prisma.post.delete({ where: { id: revision.id } });

  return Response.json(serializePartRevision(revision as any, parent, 'view'));
}
