import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

// ─── GET /api/font-collections ───
// Requires: Administrator role (edit_theme_options)
// Query params: page (default 1), per_page (default 10, max 100)
// Returns: { items: [...], total: N, total_pages: N }

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const options = await prisma.option.findMany({
    where: { optionName: { startsWith: 'font_collection_' } },
  });

  const collections = options.map((o) => JSON.parse(o.optionValue ?? '{}'));

  const { searchParams } = req.nextUrl;
  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const perPage = Math.min(100, Math.max(1, Number(searchParams.get('per_page') ?? 10)));
  const total = collections.length;
  const totalPages = total === 0 ? 0 : Math.ceil(total / perPage);
  const items = collections.slice((page - 1) * perPage, page * perPage);

  return Response.json({ items, total, total_pages: totalPages });
}

// ─── POST /api/font-collections (and any other non-GET method) ───
// Font collections are read-only; creation is not supported via API.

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
