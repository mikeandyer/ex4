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

function toSlug(s: string): string {
  return s.toLowerCase().replace(/\s+/g, '-').replace(/[^a-z0-9-]/g, '') || 'user';
}

export interface InsertUserRecordCommand {
  username: string;
  email: string;
  password: string;
  slug?: string;
  roles?: string[];
  name?: string;
  first_name?: string;
  last_name?: string;
  nickname?: string;
  url?: string;
  description?: string;
  locale?: string;
  meta?: Record<string, string>;
}

export interface InsertUserRecordResult {
  id: string;
  username: string;
}

export class InsertUserRecordService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: InsertUserRecordCommand): Promise<InsertUserRecordResult> {
    if (!command.username?.trim()) throw new Error('username is required');
    if (!command.email?.trim()) throw new Error('email is required');
    if (!command.password) throw new Error('password is required');

    const baseSlug = command.slug ?? toSlug(command.username);
    let slug = baseSlug;
    for (let i = 2; ; i++) {
      const existing = await this.prisma.user.findUnique({ where: { slug } });
      if (!existing) break;
      slug = `${baseSlug}-${i}`;
    }

    const rolesArr = command.roles?.length
      ? command.roles.map((r) => ROLE_MAP[r.toLowerCase()] ?? r.toUpperCase())
      : ['SUBSCRIBER'];

    const user = await this.prisma.user.create({
      data: {
        username: command.username.trim(),
        email: command.email.trim(),
        slug,
        passwordHash: hashPassword(command.password),
        displayName: command.name ?? command.username,
        firstName: command.first_name ?? '',
        lastName: command.last_name ?? '',
        nickname: command.nickname ?? '',
        url: command.url ?? '',
        description: command.description ?? '',
        locale: command.locale ?? '',
        roles: rolesArr as any,
      },
    });

    if (command.meta && Object.keys(command.meta).length > 0) {
      for (const [k, v] of Object.entries(command.meta)) {
        await this.prisma.userMeta.create({
          data: {
            userId: user.id,
            metaKey: k,
            metaValue: v,
          },
        });
      }
    }

    return { id: user.id, username: user.username };
  }
}
