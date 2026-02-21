import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, errorJson } from '@/lib/auth';

// ─── Serialize comment ───

function serializeComment(comment: any, context = 'view') {
  const res: any = {
    id: comment.id,
    post: comment.postId,
    author: comment.authorId ?? '0',
    author_name: comment.authorName,
    author_url: comment.authorUrl ?? '',
    content: {
      rendered: comment.content,
    },
    date: comment.createdAt.toISOString(),
    date_gmt: comment.createdAtGmt.toISOString(),
    status: comment.status.toLowerCase(),
    type: comment.type.toLowerCase(),
    parent: comment.parentId ?? '0',
    link: `/?p=${comment.postId}#comment-${comment.id}`,
    meta: {},
  };

  if (context === 'edit') {
    res.author_email = comment.authorEmail ?? '';
    res.author_ip = comment.authorIp ?? '';
    res.author_user_agent = comment.authorUserAgent ?? '';
    res.content.raw = comment.content;
  }

  if (context === 'embed') {
    return {
      id: res.id,
      author: res.author,
      author_name: res.author_name,
      author_url: res.author_url,
      date: res.date,
      content: { rendered: comment.content },
      link: res.link,
      parent: res.parent,
      type: res.type,
    };
  }

  return res;
}

// ─── GET /api/comments/[id] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';
  const passwordParam = searchParams.get('password');
  const auth = verifyToken(req);

  // Context=edit requires Editor+ auth
  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);
  }

  const comment = await prisma.comment.findUnique({ where: { id } });
  if (!comment) return errorJson('comment not found', 404);

  // Non-approved comments: only Editor+ can see
  if (comment.status !== 'APPROVE') {
    if (!auth || !isEditorOrAbove(auth.role)) {
      return errorJson('comment not found', 404);
    }
  }

  // Password-protected post check (only if not Editor+)
  if (!isEditorOrAbove(auth?.role ?? '')) {
    const post = await prisma.post.findUnique({ where: { id: comment.postId } });
    if (post && post.password) {
      if (!passwordParam) return errorJson('password required', 403);
      if (passwordParam !== post.password) return errorJson('incorrect password', 403);
    }
  }

  return Response.json(serializeComment(comment, context));
}

// ─── PUT /api/comments/[id] ───

export async function PUT(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  // Only Editor+ can update comments
  if (!isEditorOrAbove(auth.role)) {
    return errorJson('permission denied', 403);
  }

  const comment = await prisma.comment.findUnique({ where: { id } });
  if (!comment) return errorJson('comment not found', 404);

  const body = await req.json();

  const updateData: Record<string, unknown> = {};

  if (body.content !== undefined) updateData.content = body.content;
  if (body.author_name !== undefined) updateData.authorName = body.author_name;
  if (body.author_email !== undefined) updateData.authorEmail = body.author_email;
  if (body.author_url !== undefined) updateData.authorUrl = body.author_url;

  if (body.status !== undefined) {
    const statusDbMap: Record<string, string> = {
      approve: 'APPROVE',
      hold: 'HOLD',
      spam: 'SPAM',
      trash: 'TRASH',
    };
    updateData.status = (statusDbMap[body.status] ?? body.status.toUpperCase()) as any;
  }

  if (body.date !== undefined) {
    // Normalize date strings without timezone to UTC
    const normalizeDate = (d: string) =>
      d.includes('Z') || d.includes('+') || /[+-]\d{2}:\d{2}$/.test(d) ? d : d + 'Z';
    const date = new Date(normalizeDate(body.date));
    updateData.createdAt = date;
    updateData.createdAtGmt = date;
  }

  await prisma.comment.update({
    where: { id },
    data: updateData as any,
  });

  // Update meta if provided
  if (body.meta !== undefined && typeof body.meta === 'object') {
    await prisma.commentMeta.deleteMany({ where: { commentId: id } });
    const metaEntries = Object.entries(body.meta as Record<string, string>);
    if (metaEntries.length > 0) {
      await prisma.commentMeta.createMany({
        data: metaEntries.map(([key, value]) => ({
          commentId: id,
          metaKey: key,
          metaValue: String(value),
        })),
      });
    }
  }

  const updated = await prisma.comment.findUnique({ where: { id } });
  return Response.json(serializeComment(updated!, 'edit'));
}

// ─── POST /api/comments/[id] (update alias) ───

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  return PUT(req, { params });
}

// ─── DELETE /api/comments/[id] ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  // Only Editor+ can delete comments
  if (!isEditorOrAbove(auth.role)) {
    return errorJson('permission denied', 403);
  }

  const comment = await prisma.comment.findUnique({ where: { id } });
  if (!comment) return errorJson('comment not found', 404);

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force') === 'true';

  if (force) {
    // Permanent delete: remove meta first, then comment
    await prisma.commentMeta.deleteMany({ where: { commentId: id } });
    const serialized = serializeComment(comment, 'view');
    await prisma.comment.delete({ where: { id } });
    return Response.json(serialized);
  }

  // Soft delete: move to trash
  const trashed = await prisma.comment.update({
    where: { id },
    data: { status: 'TRASH' },
  });

  return Response.json(serializeComment(trashed, 'view'));
}
