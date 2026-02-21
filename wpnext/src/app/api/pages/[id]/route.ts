import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, canEditPost, errorJson } from '@/lib/auth';
import {
  findPostWithRelations,
  serializePost,
  canSetStatus,
  statusToDb,
  openClosedToDb,
} from '@/lib/posts';

const VALID_PAGE_TEMPLATES = ['', 'full-width'];

function validatePageTemplate(template: string | undefined): string | null {
  if (template === undefined) return null;
  if (!VALID_PAGE_TEMPLATES.includes(template)) return 'invalid page template';
  return null;
}

function serializePage(
  post: NonNullable<Awaited<ReturnType<typeof findPostWithRelations>>>,
  context: string = 'view',
) {
  const base = serializePost(post, context) as Record<string, unknown>;
  // Remove post-specific fields not relevant to pages
  delete base.format;
  delete base.categories;
  delete base.tags;
  delete base.sticky;
  // Add page-specific fields
  base.parent = post.parentId ?? 0;
  base.menu_order = post.menuOrder;
  return base;
}

// ─── GET /api/pages/[id] ───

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
  if (!post || post.type !== 'PAGE') {
    return errorJson('page not found', 404);
  }

  const status = post.status;

  // Visibility rules
  if (status === 'PUBLISH') {
    // Password-protected pages
    if (post.password) {
      const isOwnerOrEditor = auth && (post.authorId === auth.userId || isEditorOrAbove(auth.role));
      if (!isOwnerOrEditor) {
        if (!passwordParam) return errorJson('password required', 403);
        if (passwordParam !== post.password) return errorJson('incorrect password', 403);
      }
    }
    // Public - anyone can view
  } else if (status === 'PRIVATE') {
    // Only Editor+ can view private pages
    if (!auth || !isEditorOrAbove(auth.role)) {
      return errorJson('page not found', 404);
    }
  } else if (status === 'DRAFT' || status === 'PENDING' || status === 'TRASH') {
    // Author own or Editor+
    if (!auth || (!isEditorOrAbove(auth.role) && post.authorId !== auth.userId)) {
      return errorJson('page not found', 404);
    }
  } else {
    return errorJson('page not found', 404);
  }

  // Context=edit requires edit permission
  if (context === 'edit') {
    if (!auth || !canEditPost(auth.role, post.authorId, auth.userId)) {
      return errorJson('permission denied', 403);
    }
  }

  return Response.json(serializePage(post, context));
}

// ─── PUT /api/pages/[id] ───

export async function PUT(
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

  const body = await req.json();

  // Validate template
  if (body.template !== undefined) {
    const templateErr = validatePageTemplate(body.template);
    if (templateErr) return errorJson(templateErr, 400);
  }

  // Status restrictions
  if (body.status !== undefined && !canSetStatus(auth.role, body.status)) {
    return errorJson('permission denied', 403);
  }

  // Author change: Editor+ only
  if (body.author !== undefined && body.author !== post.authorId && !isEditorOrAbove(auth.role)) {
    return errorJson('permission denied', 403);
  }

  // Validate parent page if provided
  if (body.parent !== undefined) {
    if (body.parent !== 0 && body.parent !== null && body.parent !== '') {
      // Cannot be its own parent
      if (body.parent === id) {
        return errorJson('page cannot be its own parent', 400);
      }
      const parentPage = await prisma.post.findFirst({
        where: { id: body.parent, type: 'PAGE' },
      });
      if (!parentPage) {
        return errorJson('parent page not found', 400);
      }
    }
  }

  // Build update data
  const updateData: Record<string, unknown> = {};

  if (body.title !== undefined) updateData.title = body.title;
  if (body.content !== undefined) updateData.content = body.content;
  if (body.excerpt !== undefined) updateData.excerpt = body.excerpt;
  if (body.status !== undefined) updateData.status = statusToDb(body.status);
  if (body.comment_status !== undefined) updateData.commentStatus = openClosedToDb(body.comment_status);
  if (body.ping_status !== undefined) updateData.pingStatus = openClosedToDb(body.ping_status);
  if (body.author !== undefined) updateData.authorId = body.author;
  if (body.slug !== undefined) updateData.slug = body.slug;
  if (body.password !== undefined) updateData.password = body.password || null;
  if (body.template !== undefined) updateData.template = body.template;
  if (body.menu_order !== undefined) updateData.menuOrder = body.menu_order;

  // Handle parent
  if (body.parent !== undefined) {
    if (body.parent === 0 || body.parent === null || body.parent === '') {
      updateData.parentId = null;
    } else {
      updateData.parentId = body.parent;
    }
  }

  // Set publishedAt on publish
  if (body.status === 'publish' && post.status !== 'PUBLISH') {
    const now = new Date();
    updateData.publishedAt = now;
    updateData.publishedAtGmt = now;
  }

  // Update page
  await prisma.post.update({
    where: { id },
    data: updateData as any,
  });

  // Update meta if provided
  if (body.meta !== undefined) {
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
  return Response.json(serializePage(updated!, 'edit'));
}

// ─── DELETE /api/pages/[id] ───

export async function DELETE(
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

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force') === 'true';

  if (force) {
    // Permanent delete - update child pages' parentId to null first
    await prisma.post.updateMany({
      where: { parentId: id, type: 'PAGE' },
      data: { parentId: null },
    });
    const serialized = serializePage(post, 'view');
    await prisma.post.delete({ where: { id } });
    return Response.json(serialized);
  }

  // Soft delete: move to trash
  const trashed = await prisma.post.update({
    where: { id },
    data: { status: 'TRASH' },
    include: { meta: true, termRelationships: { include: { term: true } } },
  });

  return Response.json(serializePage(trashed, 'view'));
}
