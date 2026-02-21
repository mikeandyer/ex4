import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

function isAdmin(role: string) {
  return role === 'ADMINISTRATOR';
}

function parseMeta(metaValue: string | null | undefined): object {
  if (!metaValue) return {};
  try {
    return JSON.parse(metaValue);
  } catch {
    return {};
  }
}

// ─── GET /api/global-styles/[id]/revisions/[revision_id] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string; revision_id: string }> },
) {
  const { id, revision_id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdmin(auth.role)) return errorJson('permission denied', 403);

  const parent = await prisma.post.findUnique({ where: { id } });
  if (!parent || parent.type !== 'WP_GLOBAL_STYLES') {
    return errorJson('global styles not found', 404);
  }

  const revision = await prisma.post.findUnique({
    where: { id: revision_id },
    include: { meta: true },
  });

  if (!revision || revision.type !== 'REVISION' || revision.parentId !== id) {
    return errorJson('revision not found', 404);
  }

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  const fmt = (d: Date) => d.toISOString().slice(0, 19);
  const stylesMeta = revision.meta.find((m) => m.metaKey === '_wp_global_styles');
  const settingsMeta = revision.meta.find((m) => m.metaKey === '_wp_global_styles_settings');

  const base = {
    id: revision.id,
    author: revision.authorId,
    date: fmt(revision.publishedAt ?? revision.createdAt),
    parent: revision.parentId ?? '',
    styles: parseMeta(stylesMeta?.metaValue),
    settings: parseMeta(settingsMeta?.metaValue),
  };

  if (context === 'embed') {
    return Response.json({ id: base.id, author: base.author, date: base.date });
  }

  return Response.json(base);
}
