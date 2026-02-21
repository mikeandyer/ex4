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

function serializeRevision(
  rev: {
    id: string;
    authorId: string;
    parentId: string | null;
    publishedAt: Date | null;
    createdAt: Date;
    meta: { metaKey: string; metaValue: string | null }[];
  },
) {
  const fmt = (d: Date) => d.toISOString().slice(0, 19);
  const stylesMeta = rev.meta.find((m) => m.metaKey === '_wp_global_styles');
  const settingsMeta = rev.meta.find((m) => m.metaKey === '_wp_global_styles_settings');
  return {
    id: rev.id,
    author: rev.authorId,
    date: fmt(rev.publishedAt ?? rev.createdAt),
    parent: rev.parentId ?? '',
    styles: parseMeta(stylesMeta?.metaValue),
    settings: parseMeta(settingsMeta?.metaValue),
  };
}

// ─── GET /api/global-styles/[id]/revisions ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdmin(auth.role)) return errorJson('permission denied', 403);

  const parent = await prisma.post.findUnique({ where: { id } });
  if (!parent || parent.type !== 'WP_GLOBAL_STYLES') {
    return errorJson('global styles not found', 404);
  }

  const { searchParams } = req.nextUrl;
  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const perPage = Math.min(100, Number(searchParams.get('per_page') ?? 10));

  const total = await prisma.post.count({
    where: { parentId: id, type: 'REVISION' },
  });

  const revisions = await prisma.post.findMany({
    where: { parentId: id, type: 'REVISION' },
    include: { meta: true },
    orderBy: { createdAt: 'desc' },
    skip: (page - 1) * perPage,
    take: perPage,
  });

  const totalPages = Math.ceil(total / perPage) || 1;
  const serialized = revisions.map((r) => serializeRevision(r));

  return Response.json(
    {
      items: serialized,
      revisions: serialized,
      total,
      total_pages: totalPages,
      page,
      per_page: perPage,
    },
    {
      headers: {
        'X-WP-Total': String(total),
        'X-WP-TotalPages': String(totalPages),
      },
    },
  );
}
