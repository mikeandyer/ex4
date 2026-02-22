import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, errorJson } from '@/lib/auth';

const fmt = (d: Date) => d.toISOString().slice(0, 19);

function serializeNavigation(post: any) {
  return {
    id: post.id,
    date: fmt(post.publishedAt ?? post.createdAt),
    date_gmt: fmt(post.publishedAtGmt ?? post.createdAtGmt),
    guid: { rendered: post.guid ?? `/?p=${post.id}` },
    link: `/?p=${post.id}`,
    modified: fmt(post.updatedAt),
    modified_gmt: fmt(post.updatedAtGmt),
    slug: post.slug,
    status: post.status.toLowerCase(),
    type: 'wp_navigation',
    title: { rendered: post.title },
    content: { rendered: post.content ?? '', protected: false },
    author: post.authorId,
  };
}

// ─── POST /api/navigations/[id]/restore ───

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const post = await prisma.post.findFirst({ where: { id, type: 'WP_NAVIGATION' } });
  if (!post) return errorJson('navigation not found', 404);

  if (post.status !== 'TRASH') {
    return errorJson('navigation is not in trash', 422);
  }

  const restored = await prisma.post.update({
    where: { id },
    data: { status: 'DRAFT' },
  });

  return Response.json(serializeNavigation(restored));
}
