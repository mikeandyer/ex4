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

// GET /api/font-families/[id]
export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isContributorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const { id } = await params;

  const ff = await prisma.fontFamily.findUnique({
    where: { id },
    include: { fontFaces: true },
  });

  if (!ff) return errorJson('font family not found', 404);

  return Response.json(serializeFontFamily(ff));
}

// POST /api/font-families/[id] (update)
export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { id } = await params;

  const existing = await prisma.fontFamily.findUnique({
    where: { id },
    include: { fontFaces: true },
  });
  if (!existing) return errorJson('font family not found', 404);

  const body = await req.json();
  const settings = body.font_family_settings ?? {};

  if ('slug' in settings) return errorJson('slug is immutable', 400);

  const updated = await prisma.fontFamily.update({
    where: { id },
    data: {
      ...(settings.name !== undefined ? { name: settings.name } : {}),
      ...(settings.fontFamily !== undefined ? { fontFamily: settings.fontFamily } : {}),
      ...(settings.preview !== undefined ? { preview: settings.preview } : {}),
    },
    include: { fontFaces: true },
  });

  return Response.json(serializeFontFamily(updated));
}

// PUT /api/font-families/[id] (update alias)
export async function PUT(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  return POST(req, { params });
}

// DELETE /api/font-families/[id]
export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ id: string }> },
) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { id } = await params;
  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force');

  if (force !== 'true') return errorJson('font families do not support trashing', 400);

  const existing = await prisma.fontFamily.findUnique({
    where: { id },
    include: { fontFaces: true },
  });
  if (!existing) return errorJson('font family not found', 404);

  const previous = serializeFontFamily(existing);

  // Delete all font faces first
  await prisma.fontFace.deleteMany({ where: { fontFamilyId: id } });
  // Delete the font family
  await prisma.fontFamily.delete({ where: { id } });

  return Response.json({ deleted: true, previous });
}
