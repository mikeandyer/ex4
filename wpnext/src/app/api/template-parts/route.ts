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

export function serializeTemplatePart(post: PostWithMeta, context: string) {
  const metaMap = new Map(post.meta.map((m) => [m.metaKey, m.metaValue]));

  const compoundId = metaMap.get('_wp_template_id') ?? post.id;
  const theme = metaMap.get('_template_theme') ?? '';
  const source = metaMap.get('_template_source') ?? 'custom';
  const origin = metaMap.get('_template_origin');
  const hasThemeFile = metaMap.get('_template_has_theme_file') === 'true';
  const area = metaMap.get('area');

  const titleStr = post.title ?? '';
  const contentStr = post.content ?? '';
  const description = post.excerpt ?? '';
  const status = post.status.toLowerCase();

  if (context === 'embed') {
    const embed: Record<string, unknown> = {
      id: compoundId,
      slug: post.slug,
      theme,
      type: 'wp_template_part',
    };
    if (area) embed['area'] = area;
    return embed;
  }

  const result: Record<string, unknown> = {
    id: compoundId,
    slug: post.slug,
    theme,
    type: 'wp_template_part',
    source,
    status,
    description,
    title: { raw: titleStr, rendered: titleStr },
    content: { raw: contentStr, rendered: contentStr },
    author: post.authorId,
    modified: post.updatedAt.toISOString(),
    date: post.createdAt.toISOString(),
    has_theme_file: hasThemeFile,
  };

  if (origin) result['origin'] = origin;
  if (area) result['area'] = area;

  return result;
}

export async function findTemplatePartById(id: string): Promise<PostWithMeta | null> {
  let post = (await prisma.post.findUnique({
    where: { id },
    include: { meta: true },
  })) as PostWithMeta | null;

  if (post && (post as any).type !== 'WP_TEMPLATE_PART') post = null;

  if (!post) {
    const metaRecord = await prisma.postMeta.findFirst({
      where: { metaKey: '_wp_template_id', metaValue: id },
    });
    if (metaRecord) {
      post = (await prisma.post.findUnique({
        where: { id: metaRecord.postId },
        include: { meta: true },
      })) as PostWithMeta | null;
      if (post && (post as any).type !== 'WP_TEMPLATE_PART') post = null;
    }
  }

  return post;
}

// ─── GET /api/template-parts ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';
  const area = searchParams.get('area');

  const posts = await prisma.post.findMany({
    where: {
      type: 'WP_TEMPLATE_PART' as any,
      status: { not: 'TRASH' as any },
      ...(area ? { meta: { some: { metaKey: 'area', metaValue: area } } } : {}),
    },
    include: { meta: true },
    orderBy: { updatedAt: 'desc' },
  });

  return Response.json(posts.map((p) => serializeTemplatePart(p as PostWithMeta, context)));
}

// ─── POST /api/template-parts ───

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const body = await req.json();

  const slug = body.slug?.trim();
  if (!slug) return errorJson('slug is required', 400);

  const area = body.area?.trim();
  if (!area) return errorJson('area is required', 400);

  const activeTheme = await prisma.theme.findFirst({ where: { status: 'active' } });
  const themeName = activeTheme?.stylesheet ?? 'default';

  const status = (body.status ?? 'PUBLISH').toUpperCase();
  const post = await prisma.post.create({
    data: {
      authorId: auth.userId,
      title: body.title ?? slug,
      slug,
      status: status as any,
      type: 'WP_TEMPLATE_PART' as any,
      content: body.content ?? '',
      excerpt: body.description ?? '',
    },
  });

  const compoundId = `${themeName}//${slug}`;
  const metaEntries: { metaKey: string; metaValue: string }[] = [
    { metaKey: '_wp_template_id', metaValue: compoundId },
    { metaKey: '_template_theme', metaValue: themeName },
    { metaKey: '_template_source', metaValue: 'custom' },
    { metaKey: '_template_has_theme_file', metaValue: 'false' },
    { metaKey: 'area', metaValue: area },
  ];

  for (const entry of metaEntries) {
    await prisma.postMeta.create({ data: { postId: post.id, ...entry } });
  }

  const created = await prisma.post.findUnique({
    where: { id: post.id },
    include: { meta: true },
  });

  return Response.json(serializeTemplatePart(created as PostWithMeta, 'edit'), { status: 201 });
}
