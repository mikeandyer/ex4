import { PrismaClient } from '@generated/prisma';

export interface CheckCreatePermissionsCommand {
  userId?: string;
  role?: string;
  status?: string;
  sticky?: boolean;
  authorName?: string;
  categoryIds?: (string | number)[];
  tagIds?: (string | number)[];
}

// WordPress role → capabilities mapping
const ROLE_CAPABILITIES: Record<string, Set<string>> = {
  SUBSCRIBER: new Set(),
  CONTRIBUTOR: new Set(['create_posts']),
  AUTHOR: new Set(['create_posts', 'publish_posts', 'assign_term']),
  EDITOR: new Set(['create_posts', 'publish_posts', 'edit_others_posts', 'assign_term']),
  ADMINISTRATOR: new Set(['create_posts', 'publish_posts', 'edit_others_posts', 'assign_term']),
};

export class CheckCreatePermissionsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: CheckCreatePermissionsCommand): Promise<void> {
    if (!command.userId) {
      throw new Error('authentication required');
    }

    const user = await this.prisma.user.findUnique({ where: { id: command.userId } });
    if (!user) {
      throw new Error('authentication required');
    }

    const role = (user.roles[0] ?? 'SUBSCRIBER').toUpperCase();
    const caps = ROLE_CAPABILITIES[role] ?? new Set();

    if (!caps.has('create_posts')) {
      throw new Error('permission denied');
    }

    if (command.status && ['publish', 'private', 'future'].includes(command.status)) {
      if (!caps.has('publish_posts')) {
        throw new Error('permission denied');
      }
    }

    if (command.sticky) {
      if (!caps.has('edit_others_posts')) {
        throw new Error('permission denied');
      }
    }

    if (command.authorName) {
      if (!caps.has('edit_others_posts')) {
        throw new Error('permission denied');
      }
    }

    if ((command.categoryIds && command.categoryIds.length > 0) ||
        (command.tagIds && command.tagIds.length > 0)) {
      if (!caps.has('assign_term')) {
        throw new Error('permission denied');
      }
    }
  }
}
