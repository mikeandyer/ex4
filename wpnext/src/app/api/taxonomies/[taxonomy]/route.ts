import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isEditorOrAbove, errorJson } from '@/lib/auth';

function serializeTaxonomy(data: Record<string, unknown>, context: string) {
  if (context === 'embed') {
    return { name: data['name'], slug: data['slug'] };
  }

  const base = {
    name: data['name'],
    slug: data['slug'],
    description: data['description'] ?? '',
    hierarchical: data['hierarchical'],
    types: data['types'] ?? [],
    rest_base: data['rest_base'] ?? data['slug'],
    rest_namespace: data['rest_namespace'] ?? 'wp/v2',
  };

  if (context === 'edit') {
    return {
      ...base,
      capabilities: {},
      labels: {},
      show_cloud: false,
      visibility: {},
    };
  }

  return base;
}

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<Record<string, string>> },
) {
  const { taxonomy: slug } = await params;
  const { searchParams } = req.nextUrl;
  const auth = verifyToken(req);
  const context = searchParams.get('context') ?? 'view';

  if (!slug) return errorJson('taxonomy not found', 404);

  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);
  }

  const option = await prisma.option.findUnique({
    where: { optionName: `registered_taxonomy_${slug}` },
  });

  if (!option || !option.optionValue) return errorJson('taxonomy not found', 404);

  const taxData = JSON.parse(option.optionValue) as Record<string, unknown>;
  return Response.json(serializeTaxonomy(taxData, context));
}
