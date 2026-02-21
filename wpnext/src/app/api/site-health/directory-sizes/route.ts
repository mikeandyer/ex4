import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

const DIRECTORY_KEYS = [
  'wordpress_size',
  'uploads_size',
  'themes_size',
  'plugins_size',
  'database_size',
  'total_size',
];

// ─── GET /api/site-health/directory-sizes ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (auth.role !== 'ADMINISTRATOR') return errorJson('permission denied', 403);

  const entries = await prisma.siteDirectorySize.findMany({
    where: { directory: { in: DIRECTORY_KEYS } },
  });

  const result: Record<string, { size: number; debug: string }> = {};

  // Populate with defaults
  for (const key of DIRECTORY_KEYS) {
    result[key] = { size: 0, debug: '0 B' };
  }

  // Override with DB values
  for (const entry of entries) {
    result[entry.directory] = {
      size: Number(entry.size),
      debug: entry.debug,
    };
  }

  return Response.json(result);
}
