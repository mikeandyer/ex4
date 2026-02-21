import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

function serializeBlockType(bt: {
  id: string;
  name: string;
  title: string;
  description: string;
  icon: string | null;
  category: string | null;
  apiVersion: number;
  attributes: unknown;
  providesContext: unknown;
  usesContext: unknown;
  supports: unknown;
  isDynamic: boolean;
  parent: unknown;
  ancestor: unknown;
  keywords: unknown;
  textdomain: string | null;
  styles: unknown;
  variations: unknown;
  example: unknown;
  editorScriptHandles: unknown;
  scriptHandles: unknown;
  viewScriptHandles: unknown;
  editorStyleHandles: unknown;
  styleHandles: unknown;
}, context: string) {
  const embed = {
    api_version: bt.apiVersion,
    title: bt.title,
    name: bt.name,
  };

  if (context === 'embed') return embed;

  return {
    ...embed,
    description: bt.description,
    icon: bt.icon,
    category: bt.category,
    attributes: bt.attributes,
    provides_context: bt.providesContext,
    uses_context: bt.usesContext,
    supports: bt.supports,
    is_dynamic: bt.isDynamic,
    parent: bt.parent,
    ancestor: bt.ancestor,
    keywords: bt.keywords,
    textdomain: bt.textdomain,
    styles: bt.styles,
    variations: bt.variations,
    example: bt.example,
    editor_script_handles: bt.editorScriptHandles,
    script_handles: bt.scriptHandles,
    view_script_handles: bt.viewScriptHandles,
    editor_style_handles: bt.editorStyleHandles,
    style_handles: bt.styleHandles,
  };
}

// ─── GET /api/block-types/[namespace] ───
// Requires: any valid auth
// Returns: array of block types in the namespace, or 404 if namespace empty

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ namespace: string }> },
) {
  const { namespace } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  const blockTypes = await prisma.blockType.findMany({
    where: { name: { startsWith: `${namespace}/` } },
    orderBy: { name: 'asc' },
  });

  if (blockTypes.length === 0) return errorJson('namespace not found', 404);

  return Response.json(blockTypes.map((bt) => serializeBlockType(bt, context)));
}
