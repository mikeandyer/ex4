import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson, isAuthorOrAbove, isEditorOrAbove } from '@/lib/auth';
import { Prisma } from '@/generated/prisma/client';

import os from 'os';
const UPLOAD_DIR = process.env.UPLOAD_DIR ?? os.tmpdir() + '/wpnext-uploads';
const MAX_FILE_SIZE = 8 * 1024 * 1024; // 8MB

const BLOCKED_MIME_TYPES = new Set([
  'application/x-msdownload',
  'application/x-httpd-php',
  'application/x-sh',
  'application/x-cgi',
  'application/x-executable',
]);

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

  // Non-image: return minimal media_details with filesize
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
    // Reduced field set: exclude description and comment_status (not in base already)
    return base;
  }

  // Full response includes description
  return { ...base, description };
}

// ─── GET /api/media ───

export async function GET(req: NextRequest) {
  const { searchParams } = req.nextUrl;
  const auth = verifyToken(req);

  const perPageRaw = Number(searchParams.get('per_page') ?? 10);
  if (perPageRaw > 100) return errorJson('per_page must not exceed 100', 400);
  const perPage = perPageRaw;

  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const offset = Number(searchParams.get('offset') ?? 0);
  const context = searchParams.get('context') ?? 'view';

  // context=edit requires authentication
  if (context === 'edit' && !auth) {
    return errorJson('authentication required', 401);
  }

  const where: Prisma.PostWhereInput = {
    type: 'ATTACHMENT',
  };

  // Status filter
  const statusParam = searchParams.get('status');
  if (statusParam) {
    // Non-inherit status requires authentication
    if (statusParam !== 'inherit' && !auth) {
      return errorJson('authentication required', 401);
    }
    const statusMap: Record<string, string> = {
      inherit: 'INHERIT', private: 'PRIVATE', trash: 'TRASH', publish: 'PUBLISH',
    };
    const dbStatus = statusMap[statusParam] ?? statusParam.toUpperCase();
    where.status = dbStatus as any;
    // For AUTHOR accessing trash: only show own items
    if (dbStatus === 'TRASH' && auth && !isEditorOrAbove(auth.role)) {
      where.authorId = auth.userId;
    }
  } else {
    where.status = 'INHERIT';
  }

  // MIME type filter
  const mimeType = searchParams.get('mime_type');
  if (mimeType) {
    where.mimeType = { contains: mimeType, mode: 'insensitive' };
  }

  // Media type filter
  const mediaType = searchParams.get('media_type');
  if (mediaType) {
    const prefixMap: Record<string, string> = {
      image: 'image/', video: 'video/', audio: 'audio/', text: 'text/', application: 'application/',
    };
    const prefix = prefixMap[mediaType];
    if (prefix) {
      where.mimeType = { startsWith: prefix, mode: 'insensitive' };
    }
  }

  // Author filter
  const authorParam = searchParams.get('author');
  if (authorParam) {
    where.authorId = { in: authorParam.split(',').map((s) => s.trim()) };
  }

  const authorExclude = searchParams.get('author_exclude');
  if (authorExclude) {
    where.authorId = { notIn: authorExclude.split(',').map((s) => s.trim()) };
  }

  // Parent filter (parent=0 means no parent / null parentId)
  const parentParam = searchParams.get('parent');
  if (parentParam !== null) {
    if (parentParam === '0' || parentParam === '') {
      where.parentId = null;
    } else {
      where.parentId = parentParam;
    }
  }

  // Legacy no_parent param
  const noParentParam = searchParams.get('no_parent');
  if (noParentParam === 'true') {
    where.parentId = null;
  }

  // Include/Exclude IDs
  const includeParam = searchParams.get('include');
  if (includeParam) {
    where.id = { in: includeParam.split(',').map((s) => s.trim()) };
  }

  const excludeParam = searchParams.get('exclude');
  if (excludeParam) {
    where.id = { notIn: excludeParam.split(',').map((s) => s.trim()) };
  }

  // Slug filter
  const slugParam = searchParams.get('slug');
  if (slugParam) {
    where.slug = { in: slugParam.split(',').map((s) => s.trim()) };
  }

  // Date range
  const after = searchParams.get('after');
  const before = searchParams.get('before');
  if (after || before) {
    where.publishedAt = {};
    if (after) (where.publishedAt as Prisma.DateTimeNullableFilter).gt = new Date(after);
    if (before) (where.publishedAt as Prisma.DateTimeNullableFilter).lt = new Date(before);
  }

  // Search
  const search = searchParams.get('search');
  if (search) {
    where.OR = [
      { title: { contains: search, mode: 'insensitive' } },
    ];
  }

  // Ordering
  const orderbyParam = searchParams.get('orderby') ?? 'date';
  const orderParam = (searchParams.get('order') ?? 'desc') as 'asc' | 'desc';

  let orderBy: Prisma.PostOrderByWithRelationInput;
  switch (orderbyParam) {
    case 'title': orderBy = { title: orderParam }; break;
    case 'slug': orderBy = { slug: orderParam }; break;
    case 'author': orderBy = { authorId: orderParam }; break;
    case 'modified': orderBy = { updatedAt: orderParam }; break;
    case 'id': orderBy = { createdAt: orderParam }; break;
    default: orderBy = { publishedAt: orderParam };
  }

  const total = await prisma.post.count({ where });
  const skip = offset > 0 ? offset : (page - 1) * perPage;

  const posts = await prisma.post.findMany({
    where,
    include: { meta: true },
    orderBy,
    skip,
    take: perPage,
  });

  const baseUrl = process.env.BASE_URL ?? 'http://localhost:3000';
  const totalPages = Math.ceil(total / perPage) || 1;
  const items = posts.map((p) => serializeMedia(p, baseUrl, context));

  return Response.json(
    { items, total, total_pages: totalPages, page, per_page: perPage },
    {
      headers: {
        'X-WP-Total': String(total),
        'X-WP-TotalPages': String(totalPages),
      },
    },
  );
}

// ─── POST /api/media ───

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  // Only AUTHOR+ can upload
  if (!isAuthorOrAbove(auth.role)) {
    return errorJson('permission denied', 403);
  }

  const formData = await req.formData();
  const file = formData.get('file') as File | null;
  if (!file) return errorJson('file is required', 400);

  // File size check
  if (file.size > MAX_FILE_SIZE) {
    return errorJson('file size exceeds the limit', 413);
  }

  const mimeType = file.type || 'application/octet-stream';

  // File type restriction
  if (BLOCKED_MIME_TYPES.has(mimeType)) {
    return errorJson('file type not allowed', 415);
  }

  const title = (formData.get('title') as string | null) ?? file.name.replace(/\.[^.]+$/, '');
  const altText = (formData.get('alt_text') as string | null) ?? '';
  const caption = (formData.get('caption') as string | null) ?? '';
  const description = (formData.get('description') as string | null) ?? '';
  const postIdParam = (formData.get('post') as string | null) ?? null;
  const statusParam = (formData.get('status') as string | null) ?? 'inherit';
  const statusMap: Record<string, string> = { inherit: 'INHERIT', private: 'PRIVATE', publish: 'PUBLISH' };
  const status = statusMap[statusParam] ?? 'INHERIT';

  // Author override: only EDITOR+ can specify a different author
  const authorParam = formData.get('author') as string | null;
  let authorId = auth.userId;
  if (authorParam && authorParam !== auth.userId) {
    if (!isEditorOrAbove(auth.role)) {
      return errorJson('permission denied', 403);
    }
    authorId = authorParam;
  }

  // Post validation: validate post exists if provided
  let parentId: string | null = null;
  if (postIdParam && postIdParam !== '0') {
    const parentPost = await prisma.post.findUnique({ where: { id: postIdParam } });
    if (!parentPost) {
      return errorJson('post not found', 422);
    }
    parentId = postIdParam;
  }

  const fileName = file.name;

  // Slug generation with deduplication
  const baseSlug = fileName
    .replace(/\.[^.]+$/, '')
    .replace(/[^a-z0-9]+/gi, '-')
    .toLowerCase()
    .replace(/^-|-$/g, '');
  let slug = baseSlug;
  let slugCounter = 2;
  // eslint-disable-next-line no-constant-condition
  while (true) {
    const existing = await prisma.post.findFirst({ where: { slug, type: 'ATTACHMENT' } });
    if (!existing) break;
    slug = `${baseSlug}-${slugCounter++}`;
  }

  // Save file
  const fs = await import('fs/promises');
  const path = await import('path');
  await fs.mkdir(UPLOAD_DIR, { recursive: true });
  const destPath = path.join(UPLOAD_DIR, fileName);
  const buf = Buffer.from(await file.arrayBuffer());
  await fs.writeFile(destPath, buf);

  // Create attachment post
  const post = await prisma.post.create({
    data: {
      authorId,
      title,
      slug,
      status: status as any,
      type: 'ATTACHMENT' as any,
      mimeType,
      parentId,
      excerpt: caption || null,
      content: description || null,
    },
  });

  // Create meta entries
  const metaEntries: { metaKey: string; metaValue: string }[] = [];
  if (altText) metaEntries.push({ metaKey: '_wp_attachment_image_alt', metaValue: altText });
  metaEntries.push({ metaKey: '_wp_attached_file', metaValue: fileName });

  // Handle meta JSON field from form
  const metaParam = formData.get('meta') as string | null;
  if (metaParam) {
    try {
      const metaObj = JSON.parse(metaParam) as Record<string, string>;
      for (const [key, val] of Object.entries(metaObj)) {
        metaEntries.push({ metaKey: key, metaValue: String(val) });
      }
    } catch {
      // ignore malformed meta
    }
  }

  if (metaEntries.length > 0) {
    await prisma.postMeta.createMany({
      data: metaEntries.map((e) => ({ postId: post.id, ...e })),
    });
  }

  const created = await prisma.post.findUnique({
    where: { id: post.id },
    include: { meta: true },
  });

  const baseUrl = process.env.BASE_URL ?? 'http://localhost:3000';
  // Include raw fields in create response (creator has edit access)
  return Response.json(serializeMedia(created!, baseUrl, 'edit'), { status: 201 });
}
