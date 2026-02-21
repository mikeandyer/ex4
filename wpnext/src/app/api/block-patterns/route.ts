import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isContributorOrAbove, errorJson } from '@/lib/auth';

// ─── GET /api/block-patterns ───
// Requires: Contributor+ auth
// Returns: plain array of all block patterns

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isContributorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const patterns = await prisma.blockPattern.findMany({
    orderBy: { name: 'asc' },
  });

  return Response.json(
    patterns.map((p) => ({
      name: p.name,
      title: p.title,
      description: p.description,
      content: p.content,
      categories: p.categories,
      keywords: p.keywords,
      blockTypes: p.blockTypes,
      viewportWidth: p.viewportWidth,
      inserter: p.inserter,
      source: p.source,
    })),
  );
}
