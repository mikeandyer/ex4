import { PrismaClient } from '@generated/prisma';
import { Prisma } from '@generated/prisma/client';

export interface ApplyUserQueryFiltersCommand {
  roles?: string[];
  slug?: string;
  include?: string[];
  exclude?: string[];
  search?: string;
  has_published_posts?: boolean;
  userIds?: string[];
  memo?: Map<string, unknown>;
}

export interface ApplyUserQueryFiltersResult {
  items: { id: string }[];
  userIds?: string[];
}

export class ApplyUserQueryFiltersService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ApplyUserQueryFiltersCommand): Promise<ApplyUserQueryFiltersResult> {
    const { roles, slug, include, exclude, search, has_published_posts, userIds: inputUserIds, memo } = command;

    let baseUserIds = inputUserIds ?? (memo?.get('visibleUserIds') as string[] | undefined) ?? [];

    if (baseUserIds.length === 0) {
      const where: Prisma.UserWhereInput = {};

      if (roles?.length) {
        where.roles = { array_contains: roles };
      }

      if (slug) {
        where.slug = slug;
      }

      if (include?.length) {
        where.id = { in: include };
      }

      if (exclude?.length) {
        where.id = { notIn: exclude };
      }

      if (search) {
        where.OR = [
          { username: { contains: search, mode: 'insensitive' } },
          { displayName: { contains: search, mode: 'insensitive' } },
          { slug: { contains: search, mode: 'insensitive' } },
        ];
      }

      if (has_published_posts === true) {
        where.posts = {
          some: { status: 'PUBLISH' },
        };
      }

      const users = await this.prisma.user.findMany({
        where,
        select: { id: true },
        orderBy: { displayName: 'asc' },
      });
      baseUserIds = users.map((u) => u.id);
    }

    let userIds = baseUserIds;

    if (roles?.length || slug || include?.length || exclude?.length || search || has_published_posts) {
      const users = await this.prisma.user.findMany({
        where: {
          id: { in: baseUserIds },
          ...(slug ? { slug } : {}),
          ...(include?.length ? { id: { in: include } } : {}),
          ...(exclude?.length ? { id: { notIn: exclude } } : {}),
          ...(search
            ? {
                OR: [
                  { username: { contains: search, mode: 'insensitive' } },
                  { displayName: { contains: search, mode: 'insensitive' } },
                  { slug: { contains: search, mode: 'insensitive' } },
                ],
              }
            : {}),
          ...(has_published_posts === true ? { posts: { some: { status: 'PUBLISH' } } } : {}),
        },
        select: { id: true, roles: true },
        orderBy: { displayName: 'asc' },
      });
      let filtered = users;
      if (roles?.length) {
        filtered = filtered.filter((u) => {
          const r = u.roles as string[] | null;
          if (!r || !Array.isArray(r)) return false;
          return roles.some((role) => r.includes(role));
        });
      }
      userIds = filtered.map((u) => u.id);
    }

    return {
      items: userIds.map((id) => ({ id })),
      userIds,
    };
  }
}
