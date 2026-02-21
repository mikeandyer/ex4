import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, canEditPost, errorJson } from '@/lib/auth';
import { findPostWithRelations, serializePost } from '@/lib/posts';

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const post = await findPostWithRelations(id);
  if (!post || post.type !== 'POST') {
    return errorJson('post not found', 404);
  }

  if (!canEditPost(auth.role, post.authorId, auth.userId)) {
    return errorJson('permission denied', 403);
  }

  if (post.status !== 'TRASH') {
    return errorJson('post is not in trash', 400);
  }

  const restored = await prisma.post.update({
    where: { id },
    data: { status: 'DRAFT' },
    include: { meta: true, termRelationships: { include: { term: true } } },
  });

  return Response.json(serializePost(restored, 'view'));
}
