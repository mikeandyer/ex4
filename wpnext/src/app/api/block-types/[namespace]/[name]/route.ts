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

// ─── GET /api/block-types/[namespace]/[name] ───
// Requires: any valid auth
// Returns: single block type or 404

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ namespace: string; name: string }> },
) {
  const { namespace, name } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const { searchParams } = req.nextUrl;
  const context = searchParams.get('context') ?? 'view';

  const fullName = `${namespace}/${name}`;
  const blockType = await prisma.blockType.findUnique({
    where: { name: fullName },
  });

  if (!blockType) return errorJson('block type not found', 404);

  return Response.json(serializeBlockType(blockType, context));
}
