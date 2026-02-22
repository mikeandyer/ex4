import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isAdministrator, errorJson } from '@/lib/auth';

export type PostWithMeta = {
  id: string;
  slug: string;
  status: string;
  content: string | null;
  title: string | null;
  excerpt: string | null;
  authorId: string;
  updatedAt: Date;
  createdAt: Date;
  meta: { metaKey: string; metaValue: string }[];
};

export function serializeTemplate(post: PostWithMeta, context: string) {
  const metaMap = new Map(post.meta.map((m) => [m.metaKey, m.metaValue]));

  const compoundId = metaMap.get('_wp_template_id') ?? post.id;
  const theme = metaMap.get('_template_theme') ?? '';
  const source = metaMap.get('_template_source') ?? 'custom';
  const origin = metaMap.get('_template_origin');
  const wpIdStr = metaMap.get('_template_wp_id');
  const wpId = wpIdStr ? parseInt(wpIdStr) : undefined;
  const hasThemeFile = metaMap.get('_template_has_theme_file') === 'true';
  const isCustom = metaMap.get('_template_is_custom') !== 'false';
  const area = metaMap.get('_template_area');
  const postTypeMeta = metaMap.get('_template_post_type');

  const titleStr = post.title ?? '';
  const contentStr = post.content ?? '';
  const description = post.excerpt ?? '';
  const status = post.status.toLowerCase();

  if (context === 'embed') {
    const embed: Record<string, unknown> = {
      id: compoundId,
      slug: post.slug,
      theme,
      type: 'wp_template',
    };
    if (area) embed['area'] = area;
    return embed;
  }

  const result: Record<string, unknown> = {
    id: compoundId,
    slug: post.slug,
    theme,
    type: 'wp_template',
    source,
    status,
    description,
    title: { raw: titleStr, rendered: titleStr },
    content: { raw: contentStr, rendered: contentStr },
    author: post.authorId,
    modified: post.updatedAt.toISOString(),
    date: post.createdAt.toISOString(),
    has_theme_file: hasThemeFile,
    is_custom: isCustom,
  };

  if (origin) result['origin'] = origin;
  if (wpId !== undefined) result['wp_id'] = wpId;
  if (area) result['area'] = area;
  if (postTypeMeta) result['post_type'] = postTypeMeta;

  return result;
}

export async function findTemplateById(id: string): Promise<PostWithMeta | null> {
  let post = (await prisma.post.findUnique({
    where: { id },
    include: { meta: true },
  })) as PostWithMeta | null;

  if (post && (post as any).type !== 'WP_TEMPLATE') post = null;

  if (!post) {
    const metaRecord = await prisma.postMeta.findFirst({
      where: { metaKey: '_wp_template_id', metaValue: id },
    });
    if (metaRecord) {
      post = (await prisma.post.findUnique({
        where: { id: metaRecord.postId },
        include: { meta: true },
      })) as PostWithMeta | null;
      if (post && (post as any).type !== 'WP_TEMPLATE') post = null;
    }
  }

  return post;
}

// ─── GET /api/templates ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';
  const wpId = searchParams.get('wp_id');
  const area = searchParams.get('area');
  const postType = searchParams.get('post_type');

  const metaFilters: { metaKey: string; metaValue: string }[] = [];
  if (wpId) metaFilters.push({ metaKey: '_template_wp_id', metaValue: wpId });
  if (area) metaFilters.push({ metaKey: '_template_area', metaValue: area });
  if (postType) metaFilters.push({ metaKey: '_template_post_type', metaValue: postType });

  const posts = await prisma.post.findMany({
    where: {
      type: 'WP_TEMPLATE' as any,
      status: { not: 'TRASH' as any },
      ...(metaFilters.length > 0
        ? { AND: metaFilters.map((f) => ({ meta: { some: f } })) }
        : {}),
    },
    include: { meta: true },
    orderBy: { updatedAt: 'desc' },
  });

  return Response.json(posts.map((p) => serializeTemplate(p as PostWithMeta, context)));
}

// ─── POST /api/templates ───

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const body = await req.json();

  const slug = body.slug?.trim();
  if (!slug) return errorJson('slug is required', 400);

  const existing = await prisma.post.findFirst({
    where: { slug, type: 'WP_TEMPLATE' as any },
  });
  if (existing) return errorJson('template already exists', 400);

  const activeTheme = await prisma.theme.findFirst({ where: { status: 'active' } });
  const themeName = activeTheme?.stylesheet ?? 'default';

  const status = (body.status ?? 'publish').toUpperCase();
  const post = await prisma.post.create({
    data: {
      authorId: auth.userId,
      title: body.title ?? slug,
      slug,
      status: status as any,
      type: 'WP_TEMPLATE' as any,
      content: body.content ?? '',
      excerpt: body.description ?? '',
    },
  });

  const compoundId = `${themeName}//${slug}`;
  const wpId = Math.floor(Date.now() / 1000);
  const metaEntries: { metaKey: string; metaValue: string }[] = [
    { metaKey: '_wp_template_id', metaValue: compoundId },
    { metaKey: '_template_theme', metaValue: themeName },
    { metaKey: '_template_source', metaValue: 'custom' },
    { metaKey: '_template_is_custom', metaValue: 'true' },
    { metaKey: '_template_has_theme_file', metaValue: 'false' },
    { metaKey: '_template_wp_id', metaValue: String(wpId) },
  ];

  for (const entry of metaEntries) {
    await prisma.postMeta.create({ data: { postId: post.id, ...entry } });
  }

  const created = await prisma.post.findUnique({
    where: { id: post.id },
    include: { meta: true },
  });

  return Response.json(serializeTemplate(created as PostWithMeta, 'edit'), { status: 201 });
}
