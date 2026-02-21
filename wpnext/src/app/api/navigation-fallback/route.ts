import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isAdministrator, errorJson } from '@/lib/auth';

const fmt = (d: Date) => d.toISOString().slice(0, 19);

function serializeNavigation(post: any, context = 'view') {
  const isEdit = context === 'edit';

  const title: Record<string, unknown> = { rendered: post.title };
  if (isEdit) title.raw = post.title;

  const content: Record<string, unknown> = {
    rendered: post.content ?? '',
    protected: false,
  };
  if (isEdit) content.raw = post.content ?? '';

  const base = {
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
    title,
    content,
    author: post.authorId,
  };

  return base;
}

// ─── GET /api/navigation-fallback ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  // Find the most recent published navigation
  let navigation = await prisma.post.findFirst({
    where: { type: 'WP_NAVIGATION', status: 'PUBLISH' },
    orderBy: { publishedAt: { sort: 'desc', nulls: 'last' } },
  });

  if (!navigation) {
    // Auto-create a fallback navigation
    const now = new Date();
    navigation = await prisma.post.create({
      data: {
        authorId: auth.userId,
        title: 'Navigation',
        slug: 'navigation',
        content: null,
        status: 'PUBLISH',
        type: 'WP_NAVIGATION',
        publishedAt: now,
        publishedAtGmt: now,
        createdAt: now,
        createdAtGmt: now,
      },
    });
  }

  return Response.json(serializeNavigation(navigation, context));
}
