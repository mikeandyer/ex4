import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, canEditPost, errorJson } from '@/lib/auth';
import {
  findPostWithRelations,
  serializePost,
  validateFormat,
  canSetStatus,
  statusToDb,
  formatToDb,
  openClosedToDb,
} from '@/lib/posts';

// ─── Helpers ───

async function replaceTermRelationships(
  postId: string,
  newCategories: string[] | undefined,
  newTags: string[] | undefined,
  existing: { termId: string; term: { taxonomy: string } }[],
) {
  const finalCats = newCategories ?? existing.filter((tr) => tr.term.taxonomy === 'CATEGORY').map((tr) => tr.termId);
  const finalTags = newTags ?? existing.filter((tr) => tr.term.taxonomy === 'TAG').map((tr) => tr.termId);
  await prisma.termRelationship.deleteMany({ where: { postId } });
  const data = [
    ...finalCats.map((termId) => ({ postId, termId })),
    ...finalTags.map((termId) => ({ postId, termId })),
  ];
  if (data.length > 0) {
    await prisma.termRelationship.createMany({ data });
  }
}

// ─── GET /api/posts/[id] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';
  const passwordParam = searchParams.get('password');

  // Context=edit requires auth
  const auth = verifyToken(req);
  if (context === 'edit' && !auth) {
    return errorJson('authentication required', 401);
  }

  const post = await findPostWithRelations(id);
  if (!post || post.type !== 'POST') {
    return errorJson('post not found', 404);
  }

  const status = post.status;

  // Visibility rules
  if (status === 'PUBLISH') {
    // Password-protected posts
    if (post.password) {
      const isOwnerOrEditor = auth && (post.authorId === auth.userId || isEditorOrAbove(auth.role));
      if (!isOwnerOrEditor) {
        if (!passwordParam) return errorJson('password required', 403);
        if (passwordParam !== post.password) return errorJson('incorrect password', 403);
      }
    }
    // Public - anyone can view
  } else if (status === 'PRIVATE') {
    // Only Editor+ can view private posts
    if (!auth || !isEditorOrAbove(auth.role)) {
      return errorJson('post not found', 404);
    }
  } else if (status === 'DRAFT' || status === 'PENDING' || status === 'TRASH') {
    // Author own or Editor+
    if (!auth || (!isEditorOrAbove(auth.role) && post.authorId !== auth.userId)) {
      return errorJson('post not found', 404);
    }
  } else {
    return errorJson('post not found', 404);
  }

  // Context=edit requires edit permission
  if (context === 'edit') {
    if (!auth || !canEditPost(auth.role, post.authorId, auth.userId)) {
      return errorJson('permission denied', 403);
    }
  }

  return Response.json(serializePost(post, context));
}

// ─── PUT /api/posts/[id] ───

export async function PUT(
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

  const body = await req.json();

  // Validate format
  if (body.format !== undefined) {
    const formatErr = validateFormat(body.format);
    if (formatErr) return errorJson(formatErr, 400);
  }

  // Status restrictions
  if (body.status !== undefined && !canSetStatus(auth.role, body.status)) {
    return errorJson('permission denied', 403);
  }

  // Sticky: Editor+ only
  if (body.sticky !== undefined && !isEditorOrAbove(auth.role)) {
    return errorJson('permission denied', 403);
  }

  // Author change: Editor+ only
  if (body.author !== undefined && body.author !== post.authorId && !isEditorOrAbove(auth.role)) {
    return errorJson('permission denied', 403);
  }

  // Build update data
  const updateData: Record<string, unknown> = {};

  if (body.title !== undefined) updateData.title = body.title;
  if (body.content !== undefined) updateData.content = body.content;
  if (body.excerpt !== undefined) updateData.excerpt = body.excerpt;
  if (body.status !== undefined) updateData.status = statusToDb(body.status);
  if (body.format !== undefined) updateData.format = formatToDb(body.format);
  if (body.comment_status !== undefined) updateData.commentStatus = openClosedToDb(body.comment_status);
  if (body.ping_status !== undefined) updateData.pingStatus = openClosedToDb(body.ping_status);
  if (body.sticky !== undefined) updateData.sticky = body.sticky;
  if (body.author !== undefined) updateData.authorId = body.author;
  if (body.slug !== undefined) updateData.slug = body.slug;
  if (body.password !== undefined) updateData.password = body.password || null;

  // Set publishedAt on publish
  if (body.status === 'publish' && post.status !== 'PUBLISH') {
    const now = new Date();
    updateData.publishedAt = now;
    updateData.publishedAtGmt = now;
  }

  // Update post
  await prisma.post.update({
    where: { id },
    data: updateData as any,
  });

  // Update term relationships if categories or tags were provided
  if (body.categories !== undefined || body.tags !== undefined) {
    await replaceTermRelationships(id, body.categories, body.tags, post.termRelationships);
  }

  // Update meta if provided
  if (body.meta !== undefined) {
    // Delete existing meta and re-create
    await prisma.postMeta.deleteMany({ where: { postId: id } });
    const metaEntries = Object.entries(body.meta as Record<string, string>);
    if (metaEntries.length > 0) {
      await prisma.postMeta.createMany({
        data: metaEntries.map(([key, value]) => ({
          postId: id,
          metaKey: key,
          metaValue: String(value),
        })),
      });
    }
  }

  // Re-fetch for serialization
  const updated = await findPostWithRelations(id);
  return Response.json(serializePost(updated!, 'edit'));
}

// ─── DELETE /api/posts/[id] ───

export async function DELETE(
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

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force') === 'true';

  if (force) {
    // Permanent delete (Prisma cascade handles meta + term_relationships)
    const serialized = serializePost(post, 'view');
    await prisma.post.delete({ where: { id } });
    return Response.json(serialized);
  }

  // Soft delete: move to trash
  const trashed = await prisma.post.update({
    where: { id },
    data: { status: 'TRASH' },
    include: { meta: true, termRelationships: { include: { term: true } } },
  });

  return Response.json(serializePost(trashed, 'view'));
}
