import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isContributorOrAbove, errorJson } from '@/lib/auth';

// ─── GET /api/block-pattern-categories ───
// Requires: Contributor+ auth
// Returns: plain array of all block pattern categories

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isContributorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const categories = await prisma.blockPatternCategory.findMany({
    orderBy: { name: 'asc' },
  });

  return Response.json(
    categories.map((c) => ({
      name: c.name,
      label: c.label,
      description: c.description,
    })),
  );
}
