import { PrismaClient } from '@generated/prisma';

export interface QueryPluginListCommand {
  status?: string;
  search?: string;
  context?: string;
}

const VALID_CONTEXTS = ['view', 'edit', 'embed'];
const VALID_STATUSES = ['active', 'inactive'];

export class QueryPluginListService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryPluginListCommand): Promise<{ items: Record<string, unknown>[]; total: number }> {
    const { status, search, context = 'view' } = cmd;

    if (status && !VALID_STATUSES.includes(status)) {
      throw new Error('invalid status');
    }

    if (!VALID_CONTEXTS.includes(context)) {
      throw new Error('invalid context');
    }

    const where: { status?: string; name?: { contains: string; mode: 'insensitive' } } = {};
    if (status) where.status = status;
    if (search) where.name = { contains: search, mode: 'insensitive' };

    const plugins = await this.prisma.plugin.findMany({ where });

    const items = plugins.map((p) => {
      const base: Record<string, unknown> = {
        plugin: p.id,
        name: p.name,
        status: p.status,
        version: p.version,
      };
      if (context === 'view') {
        return { ...base, description: { rendered: p.description ?? '' } };
      }
      if (context === 'edit') {
        return {
          ...base,
          description: { raw: p.description ?? '', rendered: p.description ?? '' },
        };
      }
      if (context === 'embed') {
        return { plugin: p.id, status: p.status, name: p.name };
      }
      return base;
    });

    return { items, total: items.length };
  }
}
