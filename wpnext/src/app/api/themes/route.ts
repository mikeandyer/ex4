import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isAdministrator, errorJson } from '@/lib/auth';

function serializeTheme(
  theme: {
    stylesheet: string;
    template: string;
    name: string;
    status: string;
    isBlockTheme: boolean;
    version: string | null;
    requiresWp: string | null;
    requiresPhp: string | null;
    screenshot: string | null;
    description: string | null;
    author: string | null;
    themeSupports: unknown;
  },
  context: string,
) {
  const screenshot = theme.screenshot ?? `/wp-content/themes/${theme.stylesheet}/screenshot.png`;

  if (context === 'embed') {
    return { stylesheet: theme.stylesheet, template: theme.template, name: theme.name };
  }

  return {
    stylesheet: theme.stylesheet,
    template: theme.template,
    name: theme.name,
    description: theme.description ?? '',
    author: theme.author ?? '',
    version: theme.version ?? '',
    requires_wp: theme.requiresWp ?? '',
    requires_php: theme.requiresPhp ?? '',
    is_block_theme: theme.isBlockTheme,
    screenshot,
    status: theme.status,
    theme_supports: theme.themeSupports ?? {},
    tags: [],
  };
}

export async function GET(req: NextRequest) {
  if (req.nextUrl.pathname.endsWith('/')) {
    return errorJson('theme not found', 404);
  }
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const { searchParams } = req.nextUrl;
  const statusFilter = searchParams.get('status');
  const context = searchParams.get('context') ?? 'view';
  const adminUser = isAdministrator(auth.role);

  if (statusFilter === 'inactive' && !adminUser) {
    return errorJson('permission denied', 403);
  }

  let whereStatus: string | undefined;
  if (statusFilter) {
    whereStatus = statusFilter;
  } else if (!adminUser) {
    whereStatus = 'active';
  }

  const themes = await prisma.theme.findMany({
    where: whereStatus ? { status: whereStatus } : {},
  });

  return Response.json(themes.map((t) => serializeTheme(t as any, context)));
}
