import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isContributorOrAbove, errorJson } from '@/lib/auth';

// ─── GET /api/pattern-directory-items ───
// Proxies WordPress.org pattern directory (in test environment: reads from Option table)
// Requires: Contributor+ authentication
// Query params: keyword, category, page (default 1), per_page (default 10)
// Returns: { items: [...], total: N, total_pages: N }

interface PatternDirectoryItem {
  id: string;
  title: string;
  slug?: string;
  content?: string;
  categories?: string;
  keywords?: string;
  description?: string;
  viewport_width?: number | string;
  block_types?: string;
  pattern_id?: number | string;
  [key: string]: unknown;
}

/** Load pattern directory items from the Option table (test/fake adapter mechanism). */
async function loadPatternItems(): Promise<PatternDirectoryItem[]> {
  try {
    const opt = await prisma.option.findUnique({
      where: { optionName: 'pattern_directory_items_data' },
    });
    if (!opt?.optionValue) return [];
    return JSON.parse(opt.optionValue) as PatternDirectoryItem[];
  } catch {
    return [];
  }
}

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);

  // Must be authenticated
  if (!auth) return errorJson('authentication required', 401);

  // Must have edit_posts capability (Contributor+)
  if (!isContributorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const keyword = searchParams.get('keyword');
  const category = searchParams.get('category');
  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const perPage = Math.max(1, Number(searchParams.get('per_page') ?? 10));

  let items = await loadPatternItems();

  // Filter by keyword (comma-separated keywords field contains the keyword)
  if (keyword) {
    const kw = keyword.toLowerCase();
    items = items.filter((item) => {
      const kwField = String(item.keywords ?? '').toLowerCase();
      return kwField.split(',').map((k) => k.trim()).some((k) => k === kw || k.includes(kw));
    });
  }

  // Filter by category (comma-separated categories field contains the category)
  if (category) {
    const cat = category.toLowerCase();
    items = items.filter((item) => {
      const catField = String(item.categories ?? '').toLowerCase();
      return catField.split(',').map((c) => c.trim()).some((c) => c === cat || c.includes(cat));
    });
  }

  const total = items.length;
  const totalPages = total === 0 ? 0 : Math.ceil(total / perPage);
  const paginatedItems = items.slice((page - 1) * perPage, page * perPage);

  // Normalize numeric fields
  const serialized = paginatedItems.map((item) => ({
    ...item,
    viewport_width: item.viewport_width !== undefined ? Number(item.viewport_width) : undefined,
    pattern_id: item.pattern_id !== undefined ? Number(item.pattern_id) : undefined,
  }));

  return Response.json({
    items: serialized,
    total,
    total_pages: totalPages,
  });
}
