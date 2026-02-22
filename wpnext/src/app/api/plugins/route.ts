import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

// ─── Helpers ───

function isAdministrator(role: string): boolean {
  return role === 'ADMINISTRATOR';
}

interface PluginRow {
  id: string;
  name: string;
  status: string;
  version: string | null;
  author: string | null;
  description: string | null;
  pluginUri: string | null;
  authorUri: string | null;
  textdomain: string | null;
  requiresWp: string | null;
  requiresPhp: string | null;
  networkOnly: boolean;
  createdAt: Date;
  updatedAt: Date;
}

function serializePlugin(plugin: PluginRow, context: string = 'view'): Record<string, unknown> {
  if (context === 'embed') {
    return {
      plugin: plugin.id,
      status: plugin.status,
      name: plugin.name,
    };
  }

  const base: Record<string, unknown> = {
    plugin: plugin.id,
    status: plugin.status,
    name: plugin.name,
    version: plugin.version ?? '',
    author: plugin.author ?? '',
    plugin_uri: plugin.pluginUri ?? '',
    author_uri: plugin.authorUri ?? '',
    requires_wp: plugin.requiresWp ?? '',
    requires_php: plugin.requiresPhp ?? '',
    textdomain: plugin.textdomain ?? '',
    network_only: plugin.networkOnly,
    description: {
      rendered: plugin.description ?? '',
      ...(context === 'edit' ? { raw: plugin.description ?? '' } : {}),
    },
  };

  return base;
}

// ─── WordPress.org plugin info lookup ───

interface WpOrgPluginInfo {
  name: string;
  version: string;
  author: string;
  short_description: string;
  requires?: string;
  requires_php?: string;
  homepage?: string;
  author_profile?: string;
  slug: string;
}

async function fetchWpOrgPlugin(slug: string): Promise<WpOrgPluginInfo | null> {
  try {
    const url = `https://api.wordpress.org/plugins/info/1.0/${encodeURIComponent(slug)}.json`;
    const res = await fetch(url, { signal: AbortSignal.timeout(5000) });
    if (!res.ok) return null;
    // WordPress.org returns `false` as JSON when plugin not found
    const data: unknown = await res.json();
    if (!data || typeof data !== 'object' || !('name' in data)) return null;
    return data as WpOrgPluginInfo;
  } catch {
    return null;
  }
}

// ─── GET /api/plugins ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';
  const statusFilter = searchParams.get('status');
  const search = searchParams.get('search');

  const where: Record<string, unknown> = {};

  if (statusFilter) {
    where.status = statusFilter;
  }

  if (search) {
    where.name = { contains: search, mode: 'insensitive' };
  }

  const plugins = await prisma.plugin.findMany({
    where,
    orderBy: { createdAt: 'asc' },
  });

  const serialized = plugins.map((p) => serializePlugin(p, context));

  return Response.json(serialized);
}

// ─── POST /api/plugins ───

export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const body = await req.json() as Record<string, unknown>;
  const slug = body.slug as string | undefined;
  const statusParam = body.status as string | undefined;

  // Validate slug
  if (!slug) return errorJson('slug is required', 400);

  // Validate status if provided
  if (statusParam !== undefined && statusParam !== 'active' && statusParam !== 'inactive') {
    return errorJson('invalid plugin status', 400);
  }

  // Derive plugin ID: if slug already contains '/', use as-is; otherwise '{slug}/{slug}'
  const pluginId = slug.includes('/') ? slug : `${slug}/${slug}`;

  // Check for duplicate
  const existing = await prisma.plugin.findUnique({ where: { id: pluginId } });
  if (existing) return errorJson('plugin already installed', 409);

  // Fetch plugin info from WordPress.org
  const wpSlug = slug.includes('/') ? slug.split('/')[0] : slug;
  const wpInfo = await fetchWpOrgPlugin(wpSlug);
  if (!wpInfo) {
    return errorJson('plugin not found on wordpress.org', 404);
  }

  const now = new Date();
  try {
    const plugin = await prisma.plugin.create({
      data: {
        id: pluginId,
        name: String(wpInfo.name ?? ''),
        status: statusParam ?? 'inactive',
        version: wpInfo.version ? String(wpInfo.version) : null,
        author: wpInfo.author ? String(wpInfo.author) : null,
        description: wpInfo.short_description ? String(wpInfo.short_description) : null,
        pluginUri: wpInfo.homepage ? String(wpInfo.homepage) : null,
        authorUri: wpInfo.author_profile ? String(wpInfo.author_profile) : null,
        textdomain: wpSlug,
        requiresWp: wpInfo.requires ? String(wpInfo.requires) : null,
        requiresPhp: wpInfo.requires_php ? String(wpInfo.requires_php) : null,
        networkOnly: false,
        createdAt: now,
        updatedAt: now,
      },
    });

    return Response.json(serializePlugin(plugin, 'edit'), { status: 201 });
  } catch (err) {
    console.error('Plugin create error:', err);
    return errorJson('failed to install plugin', 500);
  }
}
