import { PrismaClient } from '@generated/prisma';

export interface QueryPluginCommand {
  pluginId: string;
  context: string;
}

const VALID_CONTEXTS = ['view', 'edit', 'embed'];

export class QueryPluginService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryPluginCommand): Promise<Record<string, unknown>> {
    const { pluginId, context } = cmd;

    if (!VALID_CONTEXTS.includes(context)) {
      throw new Error('invalid context');
    }

    const plugin = await this.prisma.plugin.findUnique({
      where: { id: pluginId },
    });

    if (!plugin) {
      throw new Error('plugin not found');
    }

    const base: Record<string, unknown> = {
      plugin: plugin.id,
      name: plugin.name,
      status: plugin.status,
      version: plugin.version,
    };

    if (context === 'view') {
      return {
        ...base,
        description: { rendered: plugin.description ?? '' },
      };
    }

    if (context === 'edit') {
      return {
        ...base,
        description: { raw: plugin.description ?? '', rendered: plugin.description ?? '' },
        author: plugin.author,
        pluginUri: plugin.pluginUri,
        authorUri: plugin.authorUri,
      };
    }

    if (context === 'embed') {
      return {
        plugin: plugin.id,
        status: plugin.status,
        name: plugin.name,
      };
    }

    return base;
  }
}
