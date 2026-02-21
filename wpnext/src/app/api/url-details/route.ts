import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

const CONTRIBUTOR_AND_ABOVE = ['CONTRIBUTOR', 'AUTHOR', 'EDITOR', 'ADMINISTRATOR'];

// ─── GET /api/url-details ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!CONTRIBUTOR_AND_ABOVE.includes(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const url = searchParams.get('url');

  if (!url || url.trim() === '') {
    return errorJson('url is required', 400);
  }

  // URL format validation
  try {
    const parsed = new URL(url);
    if (!['http:', 'https:'].includes(parsed.protocol)) {
      return errorJson('invalid url format', 400);
    }
  } catch {
    return errorJson('invalid url format', 400);
  }

  // Look up cache in DB
  const cached = await prisma.urlDetailsCache.findUnique({ where: { url } });
  if (!cached) {
    return errorJson('unable to retrieve url details', 500);
  }

  return Response.json({
    title: cached.title ?? '',
    icon: cached.icon ?? '',
    description: cached.description ?? '',
    image: cached.image ?? '',
  });
}
