import type { PrismaClient } from '@generated/prisma';

/**
 * Check requester can act on target user's application passwords.
 * Allowed: owner (requesterId === userId) or ADMINISTRATOR.
 */
export async function checkApplicationPasswordPermission(
  prisma: PrismaClient,
  requesterId: string | null,
  requesterRole: string,
  userId: string,
): Promise<void> {
  if (!requesterId) {
    throw new Error('authentication required');
  }

  const requester = await prisma.user.findUnique({ where: { id: requesterId } });
  if (!requester) {
    throw new Error('authentication required');
  }

  const role = (Array.isArray(requester.roles)
    ? (requester.roles as string[])[0]
    : JSON.parse((requester.roles as string) ?? '["SUBSCRIBER"]')[0]
  )?.toUpperCase() ?? 'SUBSCRIBER';

  const isOwner = requesterId === userId;
  const isAdmin = role === 'ADMINISTRATOR';

  if (!isOwner && !isAdmin) {
    throw new Error('permission denied');
  }
}

const UUID_REGEX =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

export function isValidUuid(value: string): boolean {
  return UUID_REGEX.test(value);
}
