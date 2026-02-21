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

// GET /api/font-families/[id]/font-faces/[faceId]
export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ id: string; faceId: string }> },
) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isContributorOrAbove(auth.role)) return errorJson('permission denied', 403);

  const { id, faceId } = await params;

  const family = await prisma.fontFamily.findUnique({ where: { id } });
  if (!family) return errorJson('font family not found', 404);

  const face = await prisma.fontFace.findUnique({ where: { id: faceId } });
  if (!face || face.fontFamilyId !== id) return errorJson('font face not found', 404);

  return Response.json(serializeFontFace(face));
}

// DELETE /api/font-families/[id]/font-faces/[faceId]
export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ id: string; faceId: string }> },
) {
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);
  if (!isAdministrator(auth.role)) return errorJson('permission denied', 403);

  const { id, faceId } = await params;
  const { searchParams } = req.nextUrl;
  const force = searchParams.get('force');

  if (force !== 'true') return errorJson('font faces do not support trashing', 400);

  const family = await prisma.fontFamily.findUnique({ where: { id } });
  if (!family) return errorJson('font family not found', 404);

  const face = await prisma.fontFace.findUnique({ where: { id: faceId } });
  if (!face || face.fontFamilyId !== id) return errorJson('font face not found', 404);

  const previous = serializeFontFace(face);

  await prisma.fontFace.delete({ where: { id: faceId } });

  return Response.json({ deleted: true, previous });
}
