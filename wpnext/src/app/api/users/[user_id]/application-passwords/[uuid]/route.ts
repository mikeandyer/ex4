import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';

function serializeAppPassword(ap: {
  id: string;
  userId: string;
  name: string;
  appId: string | null;
  lastUsed: Date | null;
  lastIp: string | null;
  createdAt: Date;
}) {
  return {
    uuid: ap.id,
    app_id: ap.appId ?? null,
    name: ap.name,
    created: ap.createdAt.toISOString(),
    last_used: ap.lastUsed?.toISOString() ?? null,
    last_ip: ap.lastIp ?? null,
  };
}

// ─── GET /api/users/[user_id]/application-passwords/[uuid] ───

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ user_id: string; uuid: string }> },
) {
  const { user_id: rawUserId, uuid } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const user_id = rawUserId === 'me' ? auth.userId : rawUserId;

  if (auth.userId !== user_id && auth.role !== 'ADMINISTRATOR') {
    return errorJson('permission denied', 403);
  }

  const targetUser = await prisma.user.findUnique({ where: { id: user_id } });
  if (!targetUser) return errorJson('user not found', 404);

  const appPassword = await prisma.applicationPassword.findFirst({
    where: { id: uuid, userId: user_id },
  });
  if (!appPassword) return errorJson('application password not found', 404);

  return Response.json(serializeAppPassword(appPassword));
}

// ─── PUT /api/users/[user_id]/application-passwords/[uuid] ───

export async function PUT(
  req: NextRequest,
  { params }: { params: Promise<{ user_id: string; uuid: string }> },
) {
  const { user_id: rawUserId, uuid } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const user_id = rawUserId === 'me' ? auth.userId : rawUserId;

  if (auth.userId !== user_id && auth.role !== 'ADMINISTRATOR') {
    return errorJson('permission denied', 403);
  }

  const targetUser = await prisma.user.findUnique({ where: { id: user_id } });
  if (!targetUser) return errorJson('user not found', 404);

  const appPassword = await prisma.applicationPassword.findFirst({
    where: { id: uuid, userId: user_id },
  });
  if (!appPassword) return errorJson('application password not found', 404);

  const body = await req.json();
  const updateData: Record<string, unknown> = {};
  if (body.name !== undefined) updateData.name = body.name;
  if (body.app_id !== undefined) updateData.appId = body.app_id;

  const updated = await prisma.applicationPassword.update({
    where: { id: uuid },
    data: updateData as any,
  });

  return Response.json(serializeAppPassword(updated));
}

// ─── DELETE /api/users/[user_id]/application-passwords/[uuid] ───

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ user_id: string; uuid: string }> },
) {
  const { user_id: rawUserId, uuid } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const user_id = rawUserId === 'me' ? auth.userId : rawUserId;

  if (auth.userId !== user_id && auth.role !== 'ADMINISTRATOR') {
    return errorJson('permission denied', 403);
  }

  const targetUser = await prisma.user.findUnique({ where: { id: user_id } });
  if (!targetUser) return errorJson('user not found', 404);

  const appPassword = await prisma.applicationPassword.findFirst({
    where: { id: uuid, userId: user_id },
  });
  if (!appPassword) return errorJson('application password not found', 404);

  await prisma.applicationPassword.delete({ where: { id: uuid } });

  return Response.json({
    deleted: true,
    previous: {
      uuid: appPassword.id,
      app_id: appPassword.appId ?? null,
      name: appPassword.name,
      created: appPassword.createdAt.toISOString(),
      last_used: appPassword.lastUsed?.toISOString() ?? null,
      last_ip: appPassword.lastIp ?? null,
    },
  });
}
