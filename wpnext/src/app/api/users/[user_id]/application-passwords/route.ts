import { NextRequest } from 'next/server';
import prisma from '@/lib/prisma';
import { verifyToken, errorJson } from '@/lib/auth';
import { randomBytes, createHash, randomUUID } from 'crypto';

function serializeAppPassword(ap: {
  id: string;
  userId: string;
  name: string;
  appId: string | null;
  lastUsed: Date | null;
  lastIp: string | null;
  createdAt: Date;
}, password?: string) {
  const result: Record<string, unknown> = {
    uuid: ap.id,
    app_id: ap.appId ?? null,
    name: ap.name,
    created: ap.createdAt.toISOString(),
    last_used: ap.lastUsed?.toISOString() ?? null,
    last_ip: ap.lastIp ?? null,
  };
  // Only include password on creation
  if (password !== undefined) result.password = password;
  return result;
}

// ─── GET /api/users/[user_id]/application-passwords ───
// Requires: auth; user can view own, Admin can view any
// Returns: plain array

export async function GET(
  req: NextRequest,
  { params }: { params: Promise<{ user_id: string }> },
) {
  const { user_id: rawUserId } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const user_id = rawUserId === 'me' ? auth.userId : rawUserId;

  // Permission: Admin can access any, otherwise must be own
  if (auth.userId !== user_id && auth.role !== 'ADMINISTRATOR') {
    return errorJson('permission denied', 403);
  }

  // Target user must exist
  const targetUser = await prisma.user.findUnique({ where: { id: user_id } });
  if (!targetUser) return errorJson('user not found', 404);

  const passwords = await prisma.applicationPassword.findMany({
    where: { userId: user_id },
    orderBy: { createdAt: 'asc' },
  });

  return Response.json(passwords.map((ap) => serializeAppPassword(ap)));
}

// ─── POST /api/users/[user_id]/application-passwords ───
// Requires: auth; user can create for self, Admin for any
// Returns: 201 with new password (plaintext password only returned once)

export async function POST(
  req: NextRequest,
  { params }: { params: Promise<{ user_id: string }> },
) {
  const { user_id: rawUserId } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const user_id = rawUserId === 'me' ? auth.userId : rawUserId;

  if (auth.userId !== user_id && auth.role !== 'ADMINISTRATOR') {
    return errorJson('permission denied', 403);
  }

  const targetUser = await prisma.user.findUnique({ where: { id: user_id } });
  if (!targetUser) return errorJson('user not found', 404);

  const body = await req.json();
  if (!body.name) return errorJson('name is required', 400);

  // Generate a random password
  const plaintext = randomBytes(24).toString('base64url');
  const passwordHash = createHash('sha256').update(plaintext).digest('hex');

  const appPassword = await prisma.applicationPassword.create({
    data: {
      userId: user_id,
      name: body.name,
      appId: body.app_id ?? randomUUID(),
      passwordHash,
    },
  });

  return Response.json(serializeAppPassword(appPassword, plaintext), { status: 201 });
}

// ─── DELETE /api/users/[user_id]/application-passwords ───
// Deletes ALL application passwords for the user
// Returns: { deleted: true, count: N }

export async function DELETE(
  req: NextRequest,
  { params }: { params: Promise<{ user_id: string }> },
) {
  const { user_id: rawUserId } = await params;
  const auth = verifyToken(req);
  if (!auth) return errorJson('authentication required', 401);

  const user_id = rawUserId === 'me' ? auth.userId : rawUserId;

  if (auth.userId !== user_id && auth.role !== 'ADMINISTRATOR') {
    return errorJson('permission denied', 403);
  }

  const targetUser = await prisma.user.findUnique({ where: { id: user_id } });
  if (!targetUser) return errorJson('user not found', 404);

  const result = await prisma.applicationPassword.deleteMany({
    where: { userId: user_id },
  });

  return Response.json({ deleted: true, count: result.count });
}
