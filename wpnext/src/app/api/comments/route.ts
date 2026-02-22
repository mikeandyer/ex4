import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, errorJson } from '@/lib/auth';
import { Prisma } from '@/generated/prisma/client';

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
    // Embed context: only minimal fields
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

// ─── GET /api/comments ───

export async function GET(req: NextRequest) {
  const { searchParams } = req.nextUrl;
  const auth = verifyToken(req);

  const context = searchParams.get('context') ?? 'view';
  const statusParam = searchParams.get('status') ?? 'approve';
  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const perPage = Number(searchParams.get('per_page') ?? 10);

  // per_page validation
  if (perPage > 100) {
    return errorJson('per_page must not exceed 100', 400);
  }

  // Context=edit requires Editor+ auth
  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);
  }

  // Status filtering: non-approve requires Editor+ auth
  if (statusParam !== 'approve') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);
  }

  // Build where clause
  const where: Prisma.CommentWhereInput = {};

  // Status filter
  const statusDbMap: Record<string, string> = {
    approve: 'APPROVE',
    hold: 'HOLD',
    spam: 'SPAM',
    trash: 'TRASH',
  };
  where.status = (statusDbMap[statusParam] ?? statusParam.toUpperCase()) as any;

  // Post filter (single or array)
  const postParam = searchParams.get('post');
  const postParams = searchParams.getAll('post[]');
  if (postParam) {
    // Could be comma-separated or single
    const postIds = postParam.includes(',') ? postParam.split(',') : [postParam];
    where.postId = postIds.length === 1 ? postIds[0] : { in: postIds };
  } else if (postParams.length > 0) {
    where.postId = { in: postParams };
  }

  // Password check for password-protected post (only when filtering by single post)
  const effectivePostId = postParam && !postParam.includes(',') ? postParam : null;
  if (effectivePostId) {
    const post = await prisma.post.findUnique({ where: { id: effectivePostId } });
    if (post && post.password && !isEditorOrAbove(auth?.role ?? '')) {
      const passwordParam = searchParams.get('password');
      if (!passwordParam) return errorJson('password required', 403);
      if (passwordParam !== post.password) return errorJson('incorrect password', 403);
    }
  }

  // Author filter
  const authorParam = searchParams.get('author');
  if (authorParam) {
    where.authorId = authorParam;
  }

  // Author exclude — also include comments with no author (null authorId)
  const authorExclude = searchParams.get('author_exclude');
  if (authorExclude) {
    where.AND = [...((where.AND as any[] | undefined) ?? []), {
      OR: [{ authorId: null }, { authorId: { not: authorExclude } }],
    }];
  }

  // Author email (Editor+ only)
  const authorEmail = searchParams.get('author_email');
  if (authorEmail) {
    if (!auth || !isEditorOrAbove(auth.role)) {
      return errorJson('permission denied', 403);
    }
    where.authorEmail = authorEmail;
  }

  // Parent filter
  const parentParam = searchParams.get('parent');
  if (parentParam !== null) {
    if (parentParam === '0') {
      where.parentId = null;
    } else {
      where.parentId = parentParam;
    }
  }

  // Include filter — support both 'include' (comma-sep) and 'include[]' (repeated)
  const includeParam = searchParams.get('include');
  const includeArrayParams = searchParams.getAll('include[]');
  let includeIds: string[] | null = null;
  if (includeParam) {
    includeIds = includeParam.split(',');
  } else if (includeArrayParams.length > 0) {
    includeIds = includeArrayParams;
  }
  if (includeIds) {
    where.id = { in: includeIds };
  }

  // Exclude filter — support both 'exclude' (comma-sep) and 'exclude[]' (repeated)
  const excludeParam = searchParams.get('exclude');
  const excludeArrayParams = searchParams.getAll('exclude[]');
  let excludeIds: string[] | null = null;
  if (excludeParam) {
    excludeIds = excludeParam.split(',');
  } else if (excludeArrayParams.length > 0) {
    excludeIds = excludeArrayParams;
  }
  if (excludeIds) {
    if (includeIds) {
      // Already has include, add NOT condition
      where.AND = [...((where.AND as any[] | undefined) ?? []), { id: { notIn: excludeIds } }];
    } else {
      where.id = { notIn: excludeIds };
    }
  }

  // Search
  const search = searchParams.get('search');
  if (search) {
    where.content = { contains: search, mode: 'insensitive' };
  }

  // Date range
  const after = searchParams.get('after');
  const before = searchParams.get('before');
  if (after || before) {
    where.createdAt = {};
    if (after) (where.createdAt as any).gt = new Date(after);
    if (before) (where.createdAt as any).lt = new Date(before);
  }

  // Type filter
  const typeParam = searchParams.get('type');
  if (typeParam) {
    const typeDbMap: Record<string, string> = {
      comment: 'COMMENT',
      pingback: 'PINGBACK',
      trackback: 'TRACKBACK',
    };
    where.type = (typeDbMap[typeParam] ?? typeParam.toUpperCase()) as any;
  }

  // Sorting
  const orderbyParam = searchParams.get('orderby') ?? 'date';
  const orderParam = (searchParams.get('order') ?? 'desc') as 'asc' | 'desc';

  let orderBy: Prisma.CommentOrderByWithRelationInput;
  switch (orderbyParam) {
    case 'date':
      orderBy = { createdAt: orderParam };
      break;
    case 'id':
      orderBy = { id: orderParam };
      break;
    default:
      orderBy = { createdAt: orderParam };
  }

  // Count total
  const total = await prisma.comment.count({ where });
  const totalPages = Math.ceil(total / perPage);
  const skip = (page - 1) * perPage;

  // Fetch comments
  const comments = await prisma.comment.findMany({
    where,
    orderBy,
    skip,
    take: perPage,
  });

  const serialized = comments.map((c) => serializeComment(c, context));

  return Response.json({
    items: serialized,
    total,
    total_pages: totalPages,
  });
}

// ─── POST /api/comments ───

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);

  const body = await req.json();

  // Check anonymous comments system setting if not authenticated
  if (!auth) {
    const option = await prisma.option.findUnique({
      where: { optionName: 'allow_anonymous_comments' },
    });
    const allowAnonymous = option?.optionValue === 'true';
    if (!allowAnonymous) {
      return errorJson('authentication required', 401);
    }
  }

  // Validate required fields
  if (!body.post) return errorJson('post is required', 400);
  if (!body.content) return errorJson('content is required', 400);

  // For anonymous: require author_name and author_email
  if (!auth) {
    if (!body.author_name) return errorJson('author_name is required for anonymous comments', 400);
    if (!body.author_email) return errorJson('author_email is required for anonymous comments', 400);
  }

  // Find the post
  const post = await prisma.post.findUnique({ where: { id: body.post } });
  if (!post) return errorJson('post not found', 404);

  // Check comment_status
  if (post.commentStatus !== 'OPEN') {
    return errorJson('comments are closed for this post', 403);
  }

  // Password-protected post check
  if (post.password && !isEditorOrAbove(auth?.role ?? '')) {
    const passwordParam = body.password ?? null;
    if (!passwordParam) return errorJson('password required', 403);
    if (passwordParam !== post.password) return errorJson('incorrect password', 403);
  }

  // Status: non-editor/admin cannot specify status
  if (body.status !== undefined) {
    if (!auth || !isEditorOrAbove(auth.role)) {
      return errorJson('permission denied', 403);
    }
  }

  // Parent comment validation
  let parentId: string | null = null;
  if (body.parent && body.parent !== '0' && body.parent !== 0) {
    const parentComment = await prisma.comment.findUnique({ where: { id: body.parent } });
    if (!parentComment) return errorJson('parent comment not found', 404);
    if (parentComment.postId !== body.post) {
      return errorJson('parent comment does not belong to this post', 400);
    }
    parentId = body.parent;
  }

  // Determine status
  const statusDbMap: Record<string, string> = {
    approve: 'APPROVE',
    hold: 'HOLD',
    spam: 'SPAM',
    trash: 'TRASH',
  };

  let status: string;
  if (body.status !== undefined && auth && isEditorOrAbove(auth.role)) {
    status = statusDbMap[body.status] ?? body.status.toUpperCase();
  } else if (auth) {
    // Authenticated user (non-editor) → APPROVE
    status = 'APPROVE';
  } else {
    // Anonymous → HOLD
    status = 'HOLD';
  }

  const now = new Date();
  const comment = await prisma.comment.create({
    data: {
      postId: body.post,
      authorId: auth?.userId ?? null,
      authorName: body.author_name ?? (auth ? auth.userId : ''),
      authorEmail: body.author_email ?? '',
      authorUrl: body.author_url ?? '',
      content: body.content,
      status: status as any,
      type: 'COMMENT',
      parentId,
      createdAt: now,
      createdAtGmt: now,
    },
  });

  // Fetch author name from user if authenticated and no author_name provided
  if (auth && !body.author_name) {
    const user = await prisma.user.findUnique({ where: { id: auth.userId } });
    if (user) {
      await prisma.comment.update({
        where: { id: comment.id },
        data: { authorName: user.displayName ?? user.username },
      });
    }
  }

  // Create meta
  if (body.meta && typeof body.meta === 'object') {
    const metaEntries = Object.entries(body.meta as Record<string, string>);
    if (metaEntries.length > 0) {
      await prisma.commentMeta.createMany({
        data: metaEntries.map(([key, value]) => ({
          commentId: comment.id,
          metaKey: key,
          metaValue: String(value),
        })),
      });
    }
  }

  // Re-fetch to get final state
  const created = await prisma.comment.findUnique({ where: { id: comment.id } });
  return Response.json(serializeComment(created!, 'edit'), { status: 201 });
}
