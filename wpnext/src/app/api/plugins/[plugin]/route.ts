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

type RouteContext = { params: Promise<{ plugin: string }> };

// ─── GET /api/plugins/[plugin] ───

export async function GET(req: NextRequest, { params }: RouteContext) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { plugin: pluginParam } = await params;
  // Next.js automatically URL-decodes params, so 'akismet%2Fakismet' → 'akismet/akismet'
  const pluginId = pluginParam;

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  const plugin = await prisma.plugin.findUnique({ where: { id: pluginId } });
  if (!plugin) return errorJson('plugin not found', 404);

  return Response.json(serializePlugin(plugin, context));
}

// ─── PUT /api/plugins/[plugin] ───

export async function PUT(req: NextRequest, { params }: RouteContext) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { plugin: pluginParam } = await params;
  const pluginId = pluginParam;

  const plugin = await prisma.plugin.findUnique({ where: { id: pluginId } });
  if (!plugin) return errorJson('plugin not found', 404);

  const body = await req.json() as Record<string, unknown>;
  const status = body.status as string | undefined;

  // Validate status
  if (!status || (status !== 'active' && status !== 'inactive')) {
    return errorJson('invalid plugin status', 400);
  }

  const updated = await prisma.plugin.update({
    where: { id: pluginId },
    data: { status },
  });

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  return Response.json(serializePlugin(updated, context));
}

// ─── DELETE /api/plugins/[plugin] ───

export async function DELETE(req: NextRequest, { params }: RouteContext) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { plugin: pluginParam } = await params;
  const pluginId = pluginParam;

  const plugin = await prisma.plugin.findUnique({ where: { id: pluginId } });
  if (!plugin) return errorJson('plugin not found', 404);

  // Plugin must be deactivated before deleting
  if (plugin.status === 'active') {
    return errorJson('plugin must be deactivated before deleting', 400);
  }

  await prisma.plugin.delete({ where: { id: pluginId } });

  return Response.json({
    ...serializePlugin(plugin, 'view'),
    deleted: true,
    previous: serializePlugin(plugin, 'view'),
  });
}
