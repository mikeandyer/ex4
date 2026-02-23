import { PrismaClient } from '@generated/prisma';

export interface AssembleUserPaginatedResponseCommand {
  per_page?: number;
  page?: number;
  offset?: number;
  orderby?: string;
  order?: string;
  context?: string;
  include?: string[];
  memo?: Map<string, unknown>;
}

export interface AssembleUserPaginatedResponseResult {
  items: Record<string, unknown>[];
  total: number;
  totalPages: number;
  page?: number;
}

export class AssembleUserPaginatedResponseService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: AssembleUserPaginatedResponseCommand): Promise<AssembleUserPaginatedResponseResult> {
    const { per_page = 10, page = 1, offset, orderby = 'name', order = 'asc', context = 'view', include, memo } = command;

    if (per_page > 100) {
      throw new Error('per_page must not exceed 100');
    }

    let userIds = (memo?.get('paginatedUserIds') as string[] | undefined) ?? (memo?.get('visibleUserIds') as string[] | undefined) ?? [];
    if (include?.length) {
      userIds = userIds.filter((id) => include.includes(id));
    }

    let users: { id: string; displayName: string | null; slug: string; email: string; registeredAt: Date; username: string; roles: unknown }[] = [];

    if (userIds.length > 0) {
      users = await this.prisma.user.findMany({
        where: { id: { in: userIds } },
        select: {
          id: true,
          displayName: true,
          slug: true,
          email: true,
          registeredAt: true,
          username: true,
          roles: true,
        },
      });

      if (orderby === 'include' && include?.length) {
        const orderMap = new Map(include.map((id, i) => [id, i]));
        users.sort((a, b) => (orderMap.get(a.id) ?? 999) - (orderMap.get(b.id) ?? 999));
      } else if (orderby === 'name') {
        users.sort((a, b) => {
          const na = (a.displayName ?? a.username ?? '').toLowerCase();
          const nb = (b.displayName ?? b.username ?? '').toLowerCase();
          return order === 'desc' ? nb.localeCompare(na) : na.localeCompare(nb);
        });
      } else if (orderby === 'id') {
        users.sort((a, b) => (order === 'desc' ? (b.id > a.id ? 1 : -1) : (a.id > b.id ? 1 : -1)));
      } else if (orderby === 'registered_date') {
        users.sort((a, b) => {
          const ta = a.registeredAt.getTime();
          const tb = b.registeredAt.getTime();
          return order === 'desc' ? tb - ta : ta - tb;
        });
      }
    }

    const total = users.length;
    const totalPages = total === 0 ? 0 : Math.ceil(total / per_page);

    const start = offset !== undefined ? offset : (page - 1) * per_page;
    const pageUsers = users.slice(start, start + per_page);

    const items = pageUsers.map((u) => {
      const base: Record<string, unknown> = {
        id: u.id,
        name: u.displayName ?? u.username,
        slug: u.slug,
      };
      if (context === 'edit') {
        base.email = u.email;
        base.roles = u.roles;
        base.username = u.username;
        base.registered_date = u.registeredAt.toISOString();
        base.capabilities = {};
      } else if (context === 'embed') {
        base.url = '';
        base.link = '';
        base.avatar_urls = {};
      }
      return base;
    });

    return { items, total, totalPages, page };
  }
}
