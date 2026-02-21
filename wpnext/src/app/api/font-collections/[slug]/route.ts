import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

// ─── GET /api/font-collections/[slug] ───
// Requires: Administrator role (edit_theme_options)
// Returns: FontCollectionResponse { slug, name, description, font_families, categories }

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ slug: string }> },
) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const { slug } = await params;

  const option = await prisma.option.findUnique({
    where: { optionName: `font_collection_${slug}` },
  });

  if (!option) return errorJson('font collection not found', 404);

  const collection = JSON.parse(option.optionValue ?? '{}');

  return Response.json(collection);
}

export async function POST() {
  return errorJson('method not allowed', 405);
}

export async function PUT() {
  return errorJson('method not allowed', 405);
}

export async function DELETE() {
  return errorJson('method not allowed', 405);
}

export async function PATCH() {
  return errorJson('method not allowed', 405);
}
