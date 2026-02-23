import { createHash } from 'node:crypto';
import { PrismaClient } from '@generated/prisma';

const ROLE_MAP: Record<string, string> = {
  administrator: 'ADMINISTRATOR',
  editor: 'EDITOR',
  author: 'AUTHOR',
  contributor: 'CONTRIBUTOR',
  subscriber: 'SUBSCRIBER',
};

function hashPassword(plain: string): string {
  return createHash('sha256').update(plain).digest('hex');
}

export interface ApplyUserUpdateCommand {
  user_id: string;
  name?: string;
  first_name?: string;
  last_name?: string;
  nickname?: string;
  url?: string;
  description?: string;
  locale?: string;
  email?: string;
  password?: string;
  slug?: string;
  roles?: string[];
  meta?: Record<string, string>;
}

export class ApplyUserUpdateService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplyUserUpdateCommand): Promise<void> {
    const userId = command.user_id;
    const user = await this.prisma.user.findUnique({ where: { id: userId } });
    if (!user) {
      throw new Error('user not found');
    }

    const hasAny =
      command.name !== undefined ||
      command.first_name !== undefined ||
      command.last_name !== undefined ||
      command.nickname !== undefined ||
      command.url !== undefined ||
      command.description !== undefined ||
      command.locale !== undefined ||
      command.email !== undefined ||
      command.password !== undefined ||
      command.slug !== undefined ||
      (command.roles !== undefined && command.roles.length > 0) ||
      (command.meta !== undefined && Object.keys(command.meta).length > 0);
    if (!hasAny) {
      throw new Error('at least one updatable field is required');
    }

    const updateData: Record<string, unknown> = {};
    if (command.name !== undefined) updateData.displayName = command.name;
    if (command.first_name !== undefined) updateData.firstName = command.first_name;
    if (command.last_name !== undefined) updateData.lastName = command.last_name;
    if (command.nickname !== undefined) updateData.nickname = command.nickname;
    if (command.url !== undefined) updateData.url = command.url;
    if (command.description !== undefined) updateData.description = command.description;
    if (command.locale !== undefined) updateData.locale = command.locale;
    if (command.email !== undefined) updateData.email = command.email;
    if (command.password !== undefined) updateData.passwordHash = hashPassword(command.password);
    if (command.slug !== undefined) updateData.slug = command.slug;
    if (command.roles !== undefined) {
      updateData.roles = command.roles.map((r) => ROLE_MAP[r.toLowerCase()] ?? r.toUpperCase()) as any;
    }

    if (Object.keys(updateData).length > 0) {
      await this.prisma.user.update({
        where: { id: userId },
        data: updateData as any,
      });
    }

    if (command.meta && Object.keys(command.meta).length > 0) {
      for (const [k, v] of Object.entries(command.meta)) {
        await this.prisma.userMeta.upsert({
          where: { userId_metaKey: { userId, metaKey: k } },
          update: { metaValue: v },
          create: {
            id: crypto.randomUUID(),
            userId,
            metaKey: k,
            metaValue: v,
          },
        });
      }
    }
  }
}
