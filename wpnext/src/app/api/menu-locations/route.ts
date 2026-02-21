import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

function isAdmin(role: string) {
  return role === 'ADMINISTRATOR';
}

// ─── GET /api/menu-locations ───

export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdmin(auth.role)) return errorJson('permission denied', 403);

  // nav_menu_locations stores { [name]: menuTermId }
  const navMenuOpt = await prisma.option.findUnique({
    where: { optionName: 'nav_menu_locations' },
  });

  if (!navMenuOpt?.optionValue) {
    return Response.json([]);
  }

  let navMenuLocations: Record<string, number> = {};
  try {
    navMenuLocations = JSON.parse(navMenuOpt.optionValue);
  } catch {
    return Response.json([]);
  }

  // _test_menu_locations_meta stores full metadata with descriptions
  const metaOpt = await prisma.option.findUnique({
    where: { optionName: '_test_menu_locations_meta' },
  });

  let locationsMeta: Array<{ name: string; description: string; menu: number }> = [];
  if (metaOpt?.optionValue) {
    try {
      locationsMeta = JSON.parse(metaOpt.optionValue);
    } catch {
      // fall through to build from nav_menu_locations
    }
  }

  // Build response list from metadata (preferred) or nav_menu_locations
  if (locationsMeta.length > 0) {
    return Response.json(locationsMeta.map((loc) => ({
      name: loc.name,
      description: loc.description,
      menu: loc.menu,
    })));
  }

  // Fallback: build from nav_menu_locations (no descriptions available)
  const result = Object.entries(navMenuLocations).map(([name, menu]) => ({
    name,
    description: '',
    menu,
  }));

  return Response.json(result);
}
