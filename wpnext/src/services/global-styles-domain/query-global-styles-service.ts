import { PrismaClient } from '@generated/prisma';

export interface QueryGlobalStylesCommand {
  globalStylesId: string;
  context: string;
}

const VALID_CONTEXTS = ['view', 'edit'];

export interface QueryGlobalStylesResult {
  id: string;
  title: Record<string, unknown>;
  styles?: Record<string, unknown>;
  settings?: Record<string, unknown>;
}

function parseMeta(metaValue: string | null | undefined): Record<string, unknown> {
  if (!metaValue) return {};
  try {
    return JSON.parse(metaValue) as Record<string, unknown>;
  } catch {
    return {};
  }
}

export class QueryGlobalStylesService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryGlobalStylesCommand): Promise<QueryGlobalStylesResult> {
    const { globalStylesId, context } = cmd;

    if (!VALID_CONTEXTS.includes(context)) {
      throw new Error('invalid context parameter');
    }

    const post = await this.prisma.post.findUnique({
      where: { id: globalStylesId },
      include: { meta: true },
    });

    if (!post || (post as { type?: string }).type !== 'WP_GLOBAL_STYLES') {
      throw new Error('global styles not found');
    }

    const stylesMeta = post.meta.find((m) => m.metaKey === '_wp_global_styles');
    const settingsMeta = post.meta.find((m) => m.metaKey === '_wp_global_styles_settings');

    const styles = parseMeta(stylesMeta?.metaValue ?? null);
    const settings = parseMeta(settingsMeta?.metaValue ?? null);

    const result: QueryGlobalStylesResult = {
      id: post.id,
      title: { rendered: post.title },
      styles,
      settings,
    };

    if (context === 'edit') {
      result.title = { raw: post.title, rendered: post.title };
    }

    return result;
  }
}
