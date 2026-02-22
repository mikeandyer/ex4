import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isAdministrator, errorJson } from '@/lib/auth';
import { findTemplatePartById, type PostWithMeta } from '../../route';

type RevisionPost = {
  id: string;
  slug: string;
  title: string | null;
  content: string | null;
  authorId: string;
  parentId: string | null;
  updatedAt: Date;
  createdAt: Date;
};

export function serializePartRevision(revision: RevisionPost, parent: PostWithMeta, context: string) {
  const titleStr = revision.title ?? '';
  const contentStr = revision.content ?? '';

  if (context === 'embed') {
    return {
      id: revision.id,
      author: revision.authorId,
      date: revision.createdAt.toISOString(),
      parent: parent.id,
    };
  }

  const base: Record<string, unknown> = {
    id: revision.id,
    parent: parent.id,
    slug: revision.slug,
    guid: revision.id,
    author: revision.authorId,
    date: revision.createdAt.toISOString(),
    date_gmt: revision.createdAt.toISOString(),
    modified: revision.updatedAt.toISOString(),
    modified_gmt: revision.updatedAt.toISOString(),
  };

  if (context === 'edit') {
    base['title'] = { raw: titleStr, rendered: titleStr };
    base['content'] = { raw: contentStr, rendered: contentStr };
  } else {
    base['title'] = { rendered: titleStr };
    base['content'] = { rendered: contentStr };
  }

  return base;
}

// ─── GET /api/template-parts/[id]/revisions ───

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
  const perPage = Number(searchParams.get('per_page') ?? 10);
  if (perPage > 100) {
    return errorJson('per_page must not exceed 100', 400);
  }
  const page = Math.max(1, Number(searchParams.get('page') ?? 1));

  const parent = await findTemplatePartById(id);
  if (!parent) return errorJson('template part not found', 404);

  const total = await prisma.post.count({
    where: { parentId: parent.id, type: 'REVISION' as any },
  });

  const revisions = await prisma.post.findMany({
    where: { parentId: parent.id, type: 'REVISION' as any },
    orderBy: { createdAt: 'desc' },
    skip: (page - 1) * perPage,
    take: perPage,
  });

  const items = revisions.map((r) => serializePartRevision(r as RevisionPost, parent, context));
  const totalPages = Math.ceil(total / perPage);

  return Response.json({ items, total, total_pages: totalPages, page, per_page: perPage });
}
