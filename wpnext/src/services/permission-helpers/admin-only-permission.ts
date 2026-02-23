/**
 * Admin-only permission check.
 * Throws "authentication required" if requesterId is null/empty.
 * Throws "permission denied" if requesterRole is not ADMINISTRATOR.
 */
export function checkAdminOnly(cmd: { requesterId?: string | null; requesterRole?: string }): void {
  const { requesterId, requesterRole } = cmd;
  if (requesterId == null || requesterId === '') {
    throw new Error('authentication required');
  }
  if (requesterRole !== 'ADMINISTRATOR') {
    throw new Error('permission denied');
  }
}
