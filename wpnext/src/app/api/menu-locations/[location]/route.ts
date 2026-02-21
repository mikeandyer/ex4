import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

function isAdmin(role: string) {
  return role === 'ADMINISTRATOR';
}

// ─── GET /api/menu-locations/[location] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ location: string }> },
) {
  const { location } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdmin(auth.role)) return errorJson('permission denied', 403);

  // Check nav_menu_locations option
  const navMenuOpt = await prisma.option.findUnique({
    where: { optionName: 'nav_menu_locations' },
  });

  if (!navMenuOpt?.optionValue) {
    return errorJson('menu location not found', 404);
  }

  let navMenuLocations: Record<string, number> = {};
  try {
    navMenuLocations = JSON.parse(navMenuOpt.optionValue);
  } catch {
    return errorJson('menu location not found', 404);
  }

  if (!(location in navMenuLocations)) {
    return errorJson('menu location not found', 404);
  }

  // Try to get full metadata (description included)
  const metaOpt = await prisma.option.findUnique({
    where: { optionName: '_test_menu_locations_meta' },
  });

  if (metaOpt?.optionValue) {
    try {
      const locationsMeta: Array<{ name: string; description: string; menu: number }> =
        JSON.parse(metaOpt.optionValue);
      const found = locationsMeta.find((l) => l.name === location);
      if (found) {
        return Response.json({ name: found.name, description: found.description, menu: found.menu });
      }
    } catch {
      // fall through
    }
  }

  // Fallback: build from nav_menu_locations
  return Response.json({ name: location, description: '', menu: navMenuLocations[location] });
}
