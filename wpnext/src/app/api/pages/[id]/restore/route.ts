import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, canEditPost, errorJson } from '@/lib/auth';
import { findPostWithRelations, serializePost } from '@/lib/posts';

function serializePage(
  post: NonNullable<Awaited<ReturnType<typeof findPostWithRelations>>>,
  context: string = 'view',
) {
  const base = serializePost(post, context) as Record<string, unknown>;
  delete base.format;
  delete base.categories;
  delete base.tags;
  delete base.sticky;
  base.parent = post.parentId ?? 0;
  base.menu_order = post.menuOrder;
  return base;
}

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const post = await findPostWithRelations(id);
  if (!post || post.type !== 'PAGE') {
    return errorJson('page not found', 404);
  }

  if (!canEditPost(auth.role, post.authorId, auth.userId)) {
    return errorJson('permission denied', 403);
  }

  if (post.status !== 'TRASH') {
    return errorJson('page is not in trash', 400);
  }

  const restored = await prisma.post.update({
    where: { id },
    data: { status: 'DRAFT' },
    include: { meta: true, termRelationships: { include: { term: true } } },
  });

  return Response.json(serializePage(restored, 'view'));
}
