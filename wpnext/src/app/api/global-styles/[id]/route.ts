import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

function isAdmin(role: string) {
  return role === 'ADMINISTRATOR';
}

function parseMeta(metaValue: string | null | undefined): object {
  if (!metaValue) return {};
  try {
    return JSON.parse(metaValue);
  } catch {
    return {};
  }
}

function serializeGlobalStyles(
  post: {
    id: string;
    title: string;
    meta: { metaKey: string; metaValue: string | null }[];
  },
) {
  const stylesMeta = post.meta.find((m) => m.metaKey === '_wp_global_styles');
  const settingsMeta = post.meta.find((m) => m.metaKey === '_wp_global_styles_settings');
  return {
    id: post.id,
    title: { rendered: post.title },
    styles: parseMeta(stylesMeta?.metaValue),
    settings: parseMeta(settingsMeta?.metaValue),
  };
}

// ─── GET /api/global-styles/[id] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdmin(auth.role)) return errorJson('permission denied', 403);

  const post = await prisma.post.findUnique({
    where: { id },
    include: { meta: true },
  });

  if (!post || post.type !== 'WP_GLOBAL_STYLES') {
    return errorJson('global styles not found', 404);
  }

  return Response.json(serializeGlobalStyles(post));
}

// ─── PUT /api/global-styles/[id] ───

export async function PUT(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const { id } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdmin(auth.role)) return errorJson('permission denied', 403);

  const post = await prisma.post.findUnique({
    where: { id },
    include: { meta: true },
  });

  if (!post || post.type !== 'WP_GLOBAL_STYLES') {
    return errorJson('global styles not found', 404);
  }

  const body = await req.json();

  // Save revision snapshot before updating
  await prisma.post.create({
    data: {
      authorId: auth.userId,
      parentId: id,
      title: post.title,
      slug: `global-styles-revision-${Date.now()}`,
      status: 'INHERIT' as any,
      type: 'REVISION' as any,
      meta: {
        create: post.meta.map((m) => ({
          metaKey: m.metaKey,
          metaValue: m.metaValue,
        })),
      },
    },
  });

  // Update styles meta
  if (body.styles !== undefined) {
    await prisma.postMeta.upsert({
      where: { postId_metaKey: { postId: id, metaKey: '_wp_global_styles' } },
      update: { metaValue: JSON.stringify(body.styles) },
      create: { postId: id, metaKey: '_wp_global_styles', metaValue: JSON.stringify(body.styles) },
    });
  }

  // Update settings meta
  if (body.settings !== undefined) {
    await prisma.postMeta.upsert({
      where: { postId_metaKey: { postId: id, metaKey: '_wp_global_styles_settings' } },
      update: { metaValue: JSON.stringify(body.settings) },
      create: { postId: id, metaKey: '_wp_global_styles_settings', metaValue: JSON.stringify(body.settings) },
    });
  }

  // Re-fetch
  const updated = await prisma.post.findUnique({
    where: { id },
    include: { meta: true },
  });

  return Response.json(serializeGlobalStyles(updated!));
}
