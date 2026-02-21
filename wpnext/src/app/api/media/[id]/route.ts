import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson, isEditorOrAbove, canEditPost } from '@/lib/auth';

const UPLOAD_DIR = process.env.UPLOAD_DIR ?? './uploads';

function mimeToMediaType(mime: string | null): string {
  if (!mime) return 'file';
  const prefix = mime.split('/')[0];
  if (['image', 'video', 'audio', 'text'].includes(prefix)) return prefix;
  return 'application';
}

function buildMediaDetails(mime: string | null, attachmentMeta: string | null | undefined) {
  const mediaType = mimeToMediaType(mime);
  const base: Record<string, unknown> = { filesize: 0 };

  if (mediaType === 'image') {
    let width = 0;
    let height = 0;
    let file = '';
    let sizes: Record<string, unknown> = {
      thumbnail: { width: 150, height: 150, mime_type: mime, source_url: '' },
      medium: { width: 300, height: 300, mime_type: mime, source_url: '' },
      full: { width: 0, height: 0, mime_type: mime, source_url: '' },
    };

    if (attachmentMeta) {
      try {
        const parsed = JSON.parse(attachmentMeta);
        width = parsed.width ?? 0;
        height = parsed.height ?? 0;
        file = parsed.file ?? '';
        if (parsed.sizes) sizes = parsed.sizes;
        if (parsed.filesize) base.filesize = parsed.filesize;
      } catch {
        // ignore
      }
    }

    return { ...base, width, height, file, sizes };
  }

  if (attachmentMeta) {
    try {
      const parsed = JSON.parse(attachmentMeta);
      if (parsed.filesize) base.filesize = parsed.filesize;
    } catch {
      // ignore
    }
  }

  return base;
}

type PostWithMeta = {
  id: string;
  title: string;
  slug: string;
  status: string;
  mimeType: string | null;
  authorId: string;
  parentId: string | null;
  excerpt: string | null;
  content: string | null;
  publishedAt: Date | null;
  createdAt: Date;
  updatedAt: Date;
  meta: { metaKey: string; metaValue: string | null }[];
};

const SYSTEM_META_PREFIXES = ['_wp_'];

function serializeMedia(post: PostWithMeta, baseUrl: string = '', context = 'view') {
  const fmt = (d: Date) => d.toISOString().slice(0, 19);
  const altMeta = post.meta.find((m) => m.metaKey === '_wp_attachment_image_alt');
  const fileMeta = post.meta.find((m) => m.metaKey === '_wp_attached_file');
  const attachmentMeta = post.meta.find((m) => m.metaKey === '_wp_attachment_metadata');

  // Custom meta (non-system keys)
  const customMeta: Record<string, string> = {};
  for (const m of post.meta) {
    if (!SYSTEM_META_PREFIXES.some((p) => m.metaKey.startsWith(p))) {
      customMeta[m.metaKey] = m.metaValue ?? '';
    }
  }

  const filePath = fileMeta?.metaValue ?? '';
  const sourceUrl = filePath ? `${baseUrl}/uploads/${filePath}` : `${baseUrl}/uploads/`;

  const titleRendered = post.title;
  const captionRendered = post.excerpt ?? '';
  const descriptionRendered = post.content ?? '';

  const includeRaw = context === 'edit';

  const title = includeRaw
    ? { rendered: titleRendered, raw: titleRendered }
    : { rendered: titleRendered };

  const caption = includeRaw
    ? { rendered: captionRendered, raw: captionRendered }
    : { rendered: captionRendered };

  const description = includeRaw
    ? { rendered: descriptionRendered, raw: descriptionRendered }
    : { rendered: descriptionRendered };

  const base: Record<string, unknown> = {
    id: post.id,
    date: fmt(post.publishedAt ?? post.createdAt),
    modified: fmt(post.updatedAt),
    slug: post.slug,
    status: post.status.toLowerCase(),
    type: 'attachment',
    link: `${baseUrl}/?attachment_id=${post.id}`,
    title,
    author: post.authorId,
    caption,
    alt_text: altMeta?.metaValue ?? '',
    media_type: mimeToMediaType(post.mimeType),
    mime_type: post.mimeType ?? '',
    media_details: buildMediaDetails(post.mimeType, attachmentMeta?.metaValue),
    post: post.parentId ?? null,
    source_url: sourceUrl,
    guid: { rendered: sourceUrl },
    meta: customMeta,
  };

  if (context === 'embed') {
    // Reduced field set: exclude description and comment_status
    return base;
  }

  // Full response includes description
  return { ...base, description };
}

// ─── GET /api/media/[id] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  const context = req.nextUrl.searchParams.get('context') ?? 'view';

  const post = await prisma.post.findUnique({
    where: { id },
    include: { meta: true },
  });

  if (!post || post.type !== 'ATTACHMENT') {
    return errorJson('media not found', 404);
  }

  // Trash media: only owner or EDITOR+ can view
  if (post.status === 'TRASH') {
    if (!auth) return errorJson('media not found', 404);
    if (!canEditPost(auth.role, post.authorId, auth.userId)) {
      return errorJson('media not found', 404);
    }
  }

  // context=edit requires auth and edit permission
  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    if (!canEditPost(auth.role, post.authorId, auth.userId)) {
      return errorJson('permission denied', 403);
    }
  }

  const baseUrl = process.env.BASE_URL ?? 'http://localhost:3000';
  return Response.json(serializeMedia(post, baseUrl, context));
}

// ─── PUT /api/media/[id] ───

export async function PUT(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const post = await prisma.post.findUnique({
    where: { id },
    include: { meta: true },
  });

  if (!post || post.type !== 'ATTACHMENT') {
    return errorJson('media not found', 404);
  }

  // Only owner or EDITOR+ can update
  if (!canEditPost(auth.role, post.authorId, auth.userId)) {
    return errorJson('permission denied', 403);
  }

  const body = await req.json();

  const updateData: Record<string, unknown> = {};
  if (body.title !== undefined) updateData.title = body.title;
  if (body.caption !== undefined) updateData.excerpt = body.caption;
  if (body.description !== undefined) updateData.content = body.description;
  if (body.slug !== undefined) updateData.slug = body.slug;

  // Author transfer: only EDITOR+ can change author
  if (body.author !== undefined) {
    if (!isEditorOrAbove(auth.role)) {
      return errorJson('permission denied', 403);
    }
    updateData.authorId = body.author;
  }

  if (body.status !== undefined) {
    const statusMap: Record<string, string> = {
      inherit: 'INHERIT', private: 'PRIVATE', trash: 'TRASH', publish: 'PUBLISH',
    };
    updateData.status = statusMap[body.status] ?? body.status.toUpperCase();
  }
  if (body.comment_status !== undefined) {
    updateData.commentStatus = body.comment_status === 'open' ? 'OPEN' : 'CLOSED';
  }
  if (body.ping_status !== undefined) {
    updateData.pingStatus = body.ping_status === 'open' ? 'OPEN' : 'CLOSED';
  }

  // Handle post (parentId) update: "0" means detach
  if (body.post !== undefined) {
    if (body.post === 0 || body.post === '0' || body.post === null) {
      updateData.parentId = null;
    } else {
      updateData.parentId = String(body.post);
    }
  }

  if (Object.keys(updateData).length > 0) {
    await prisma.post.update({
      where: { id },
      data: updateData as any,
    });
  }

  // Update alt_text meta
  if (body.alt_text !== undefined) {
    await prisma.postMeta.upsert({
      where: { postId_metaKey: { postId: id, metaKey: '_wp_attachment_image_alt' } },
      update: { metaValue: body.alt_text },
      create: { postId: id, metaKey: '_wp_attachment_image_alt', metaValue: body.alt_text },
    });
  }

  // Update meta object
  if (body.meta !== undefined) {
    const metaObj = body.meta as Record<string, string>;
    for (const [key, val] of Object.entries(metaObj)) {
      await prisma.postMeta.upsert({
        where: { postId_metaKey: { postId: id, metaKey: key } },
        update: { metaValue: String(val) },
        create: { postId: id, metaKey: key, metaValue: String(val) },
      });
    }
  }

  const updated = await prisma.post.findUnique({
    where: { id },
    include: { meta: true },
  });

  const baseUrl = process.env.BASE_URL ?? 'http://localhost:3000';
  // Return edit context response (updater has edit access)
  return Response.json(serializeMedia(updated!, baseUrl, 'edit'));
}

// ─── DELETE /api/media/[id] ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const post = await prisma.post.findUnique({
    where: { id },
    include: { meta: true },
  });

  if (!post || post.type !== 'ATTACHMENT') {
    return errorJson('media not found', 404);
  }

  // Only owner or EDITOR+ can delete
  if (!canEditPost(auth.role, post.authorId, auth.userId)) {
    return errorJson('permission denied', 403);
  }

  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force') === 'true';

  const baseUrl = process.env.BASE_URL ?? 'http://localhost:3000';
  const serialized = serializeMedia(post, baseUrl);

  if (force) {
    // Remove physical file if present
    const fileMeta = post.meta.find((m) => m.metaKey === '_wp_attached_file');
    if (fileMeta?.metaValue) {
      const fs = await import('fs/promises');
      const path = await import('path');
      const filePath = path.join(UPLOAD_DIR, fileMeta.metaValue);
      await fs.rm(filePath, { force: true });
    }
    await prisma.post.delete({ where: { id } });
    return Response.json(serialized);
  }

  // Soft-delete: move to trash
  await prisma.post.update({ where: { id }, data: { status: 'TRASH' } });
  const trashed = await prisma.post.findUnique({ where: { id }, include: { meta: true } });
  return Response.json(serializeMedia(trashed!, baseUrl));
}
