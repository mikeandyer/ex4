import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, isContributorOrAbove, errorJson } from '@/lib/auth';

function isAdministrator(role: string): boolean {
  return role === 'ADMINISTRATOR';
}

function serializeFontFace(face: any): object {
  return {
    id: face.id,
    parent: face.fontFamilyId,
    theme_json_version: 3,
    font_face_settings: {
      fontFamily: face.fontFamilyCss,
      src: face.src,
      fontStyle: face.fontStyle ?? 'normal',
      fontWeight: face.fontWeight ?? '400',
      fontDisplay: face.fontDisplay ?? 'auto',
      fontStretch: face.fontStretch ?? 'normal',
      ...(face.unicodeRange !== undefined && face.unicodeRange !== null ? { unicodeRange: face.unicodeRange } : {}),
      ...(face.preview !== undefined && face.preview !== null ? { preview: face.preview } : {}),
    },
  };
}

function serializeFontFamily(ff: any): object {
  return {
    id: ff.id,
    theme_json_version: ff.themeJsonVersion ?? 3,
    font_family_settings: {
      name: ff.name,
      slug: ff.slug,
      fontFamily: ff.fontFamily,
      ...(ff.preview !== undefined && ff.preview !== null ? { preview: ff.preview } : {}),
    },
    font_faces: (ff.fontFaces ?? []).map(serializeFontFace),
  };
}

// GET /api/font-families
export async function GET(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isContributorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const { searchParams } = req.nextUrl;
  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const perPage = Number(searchParams.get('per_page') ?? 10);
  const orderby = searchParams.get('orderby') ?? 'id';
  const order = (searchParams.get('order') ?? 'desc') as 'asc' | 'desc';
  const includeParam = searchParams.get('include');
  const includeIds = includeParam ? includeParam.split(',') : null;

  const where = includeIds ? { id: { in: includeIds } } : {};

  const total = await prisma.fontFamily.count({ where });
  const totalPages = Math.ceil(total / perPage);
  const skip = (page - 1) * perPage;

  let fontFamilies: any[];

  if (orderby === 'include' && includeIds) {
    // Fetch all matching, then sort by include order
    fontFamilies = await prisma.fontFamily.findMany({
      where,
      include: { fontFaces: true },
    });
    const orderMap = new Map(includeIds.map((id, i) => [id, i]));
    fontFamilies.sort((a, b) => (orderMap.get(a.id) ?? 0) - (orderMap.get(b.id) ?? 0));
    // Apply pagination after sorting
    fontFamilies = fontFamilies.slice(skip, skip + perPage);
  } else {
    fontFamilies = await prisma.fontFamily.findMany({
      where,
      include: { fontFaces: true },
      orderBy: { id: order },
      skip,
      take: perPage,
    });
  }

  return Response.json({
    data: fontFamilies.map(serializeFontFamily),
    total,
    total_pages: totalPages,
  });
}

// POST /api/font-families
export async function POST(req: NextRequest) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const body = await req.json();

  if (!body.font_family_settings) return errorJson('font_family_settings is required', 400);

  const settings = body.font_family_settings;
  if (!settings.name) return errorJson('name is required', 400);
  if (!settings.slug) return errorJson('slug is required', 400);
  if (!settings.fontFamily) return errorJson('fontFamily is required', 400);

  // Check slug uniqueness
  const existing = await prisma.fontFamily.findUnique({ where: { slug: settings.slug } });
  if (existing) return errorJson('slug already exists', 400);

  const ff = await prisma.fontFamily.create({
    data: {
      name: settings.name,
      slug: settings.slug,
      fontFamily: settings.fontFamily,
      preview: settings.preview ?? null,
      themeJsonVersion: body.theme_json_version ?? 3,
    },
    include: { fontFaces: true },
  });

  return Response.json(serializeFontFamily(ff), { status: 201 });
}
