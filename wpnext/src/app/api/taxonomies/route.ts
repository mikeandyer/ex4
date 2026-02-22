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

export async function GET(req: NextRequest) {
  if (req.nextUrl.pathname.endsWith('/')) {
    return errorJson('taxonomy not found', 404);
  }
  const { searchParams } = req.nextUrl;
  const auth = verifyToken(req);
  const context = searchParams.get('context') ?? 'view';

  if (context === 'edit') {
    if (!auth) return errorJson('authentication required', 401);
    if (!isEditorOrAbove(auth.role)) return errorJson('permission denied', 403);
  }

  const type = searchParams.get('type');

  const options = await prisma.option.findMany({
    where: { optionName: { startsWith: 'registered_taxonomy_' } },
  });

  const result: Record<string, unknown> = {};
  for (const opt of options) {
    const taxData = JSON.parse(opt.optionValue ?? '{}') as Record<string, unknown>;
    if (type) {
      const types = taxData['types'] as unknown[];
      if (!types?.includes(type)) continue;
    }
    const slug = taxData['slug'] as string;
    result[slug] = serializeTaxonomy(taxData, context);
  }

  return Response.json(result);
}
