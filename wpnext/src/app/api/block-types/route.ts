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

  const full = {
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

  return full;
}

// ─── GET /api/block-types ───
// Requires: any valid auth (including SUBSCRIBER)
// Query params: namespace (optional), context (view|embed|edit)
// Returns: plain array of block types

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const { searchParams } = req.nextUrl;
  const namespace = searchParams.get('namespace');
  const context = searchParams.get('context') ?? 'view';

  const where = namespace
    ? { name: { startsWith: `${namespace}/` } }
    : undefined;

  const blockTypes = await prisma.blockType.findMany({
    where,
    orderBy: { name: 'asc' },
  });

  return Response.json(blockTypes.map((bt) => serializeBlockType(bt, context)));
}
