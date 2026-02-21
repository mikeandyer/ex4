import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';
import { Prisma } from '@/generated/prisma/client';

function serializeItem(item: {
  id: string;
  name: string;
  title: string;
  description: string;
  rating: number;
  ratingCount: number;
  activeInstalls: number;
  author: string;
  icon: string | null;
  lastUpdated: Date | null;
  humanizedUpdated: string | null;
  authorBlockRating: number;
  authorBlockCount: number;
}) {
  return {
    id: item.id,
    name: item.name,
    title: item.title,
    description: item.description,
    rating: item.rating,
    rating_count: item.ratingCount,
    active_installs: item.activeInstalls,
    author: item.author,
    icon: item.icon ?? null,
    last_updated: item.lastUpdated?.toISOString() ?? null,
    humanized_updated: item.humanizedUpdated ?? null,
    author_block_rating: item.authorBlockRating,
    author_block_count: item.authorBlockCount,
  };
}

// ─── GET /api/block-directory-items ───
// Requires: auth
// Query params: term (required), page, per_page, context
// Returns: paginated { items, total, total_pages, page, per_page }

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const term = searchParams.get('term');
  if (!term) return errorJson('term parameter is required', 400);

  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const perPage = Number(searchParams.get('per_page') ?? 10);

  if (perPage > 100) return errorJson('per_page must not exceed 100', 400);

  const where: Prisma.BlockDirectoryItemWhereInput = {
    OR: [
      { name: { contains: term, mode: 'insensitive' } },
      { title: { contains: term, mode: 'insensitive' } },
      { description: { contains: term, mode: 'insensitive' } },
      { author: { contains: term, mode: 'insensitive' } },
    ],
  };

  const total = await prisma.blockDirectoryItem.count({ where });
  const items = await prisma.blockDirectoryItem.findMany({
    where,
    skip: (page - 1) * perPage,
    take: perPage,
    orderBy: { rating: 'desc' },
  });

  return Response.json({
    items: items.map(serializeItem),
    total,
    total_pages: Math.ceil(total / perPage),
    page,
    per_page: perPage,
  });
}
