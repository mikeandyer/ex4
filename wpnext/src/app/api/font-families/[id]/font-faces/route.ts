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

// GET /api/font-families/[id]/font-faces
export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isContributorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const { id } = await params;

  const family = await prisma.fontFamily.findUnique({ where: { id } });
  if (!family) return errorJson('font family not found', 404);

  const { searchParams } = req.nextUrl;
  const page = Math.max(1, Number(searchParams.get('page') ?? 1));
  const perPage = Number(searchParams.get('per_page') ?? 10);

  const where = { fontFamilyId: id };
  const total = await prisma.fontFace.count({ where });
  const totalPages = Math.ceil(total / perPage);
  const skip = (page - 1) * perPage;

  const fontFaces = await prisma.fontFace.findMany({
    where,
    skip,
    take: perPage,
  });

  return Response.json({
    items: fontFaces.map(serializeFontFace),
    total,
    total_pages: totalPages,
  });
}

// POST /api/font-families/[id]/font-faces
export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { id } = await params;

  const family = await prisma.fontFamily.findUnique({ where: { id } });
  if (!family) return errorJson('font family not found', 404);

  const body = await req.json();

  if (!body.font_face_settings) return errorJson('font_face_settings is required', 400);

  const settings = body.font_face_settings;
  if (!settings.fontFamily) return errorJson('fontFamily is required', 400);
  if (!settings.src) return errorJson('src is required', 400);

  const face = await prisma.fontFace.create({
    data: {
      fontFamilyId: id,
      fontFamilyCss: settings.fontFamily,
      src: settings.src,
      fontStyle: settings.fontStyle ?? null,
      fontWeight: settings.fontWeight ?? null,
      fontDisplay: settings.fontDisplay ?? null,
      fontStretch: settings.fontStretch ?? null,
      ascentOverride: settings.ascentOverride ?? null,
      descentOverride: settings.descentOverride ?? null,
      fontVariant: settings.fontVariant ?? null,
      fontFeatureSettings: settings.fontFeatureSettings ?? null,
      fontVariationSettings: settings.fontVariationSettings ?? null,
      lineGapOverride: settings.lineGapOverride ?? null,
      sizeAdjust: settings.sizeAdjust ?? null,
      ...(settings.unicodeRange !== undefined ? { unicodeRange: settings.unicodeRange } : {}),
      ...(settings.preview !== undefined ? { preview: settings.preview } : {}),
    },
  });

  return Response.json(serializeFontFace(face), { status: 201 });
}
