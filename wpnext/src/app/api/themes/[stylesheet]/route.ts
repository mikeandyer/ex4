import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isAdministrator, errorJson } from '@/lib/auth';

function serializeTheme(
  theme: {
    id: string;
    name: string;
    stylesheet: string;
    template: string;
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
    return {
      stylesheet: theme.stylesheet,
      template: theme.template,
      name: theme.name,
    };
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

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<Record<string, string>> },
) {
  const { stylesheet } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  if (!stylesheet) return errorJson('theme not found', 404);

  const theme = await prisma.theme.findUnique({ where: { id: stylesheet } });
  if (!theme) return errorJson('theme not found', 404);

  if (theme.status === 'inactive' && !isAdministrator(auth.role)) {
    return errorJson('permission denied', 403);
  }

  return Response.json(serializeTheme(theme as any, context));
}
