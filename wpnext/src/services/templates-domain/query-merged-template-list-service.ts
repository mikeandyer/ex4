import { PrismaClient } from '@generated/prisma';

export interface QueryMergedTemplateListCommand {
  wp_id?: number;
  area?: string;
  post_type?: string;
}

export interface QueryMergedTemplateListResult {
  templates: Array<{
    id: string;
    slug: string;
    theme: string;
    source: string;
    area?: string;
    wp_id?: number;
    post_type?: string;
  }>;
}

export class QueryMergedTemplateListService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryMergedTemplateListCommand): Promise<QueryMergedTemplateListResult & { items: unknown[]; total: number }> {
    const { wp_id, area, post_type } = cmd;

    const byId = new Map<
      string,
      { id: string; slug: string; theme: string; source: string; area?: string; wp_id?: number; post_type?: string }
    >();

    const dbParts = await this.prisma.postMeta.findMany({
      where: { metaKey: '_wp_template_id' },
      include: { post: true },
    });

    for (const m of dbParts) {
      const post = m.post as { type?: string };
      if (post?.type !== 'WP_TEMPLATE') continue;
      const compoundId = m.metaValue ?? '';
      const metaList = await this.prisma.postMeta.findMany({
        where: { postId: m.postId },
      });
      const metaMap = new Map(metaList.map((x) => [x.metaKey, x.metaValue]));
      const theme = metaMap.get('_template_theme') ?? (compoundId.includes('//') ? compoundId.split('//')[0] ?? '' : '');
      const source = metaMap.get('_template_source') ?? 'custom';
      const partArea = metaMap.get('_wp_template_area') ?? metaMap.get('area') ?? undefined;
      const wpId = metaMap.get('_template_wp_id');
      const pt = metaMap.get('_wp_template_post_type') ?? undefined;
      const slug = compoundId.includes('//') ? compoundId.split('//')[1] ?? compoundId : compoundId;
      byId.set(compoundId, {
        id: compoundId,
        slug,
        theme,
        source,
        area: partArea ?? undefined,
        wp_id: wpId ? parseInt(wpId, 10) : undefined,
        post_type: pt ?? undefined,
      });
    }

    const themeTemplatesOpt = await this.prisma.option.findUnique({
      where: { optionName: 'theme_templates' },
    });
    const themeTemplatesList: string[] = themeTemplatesOpt?.optionValue
      ? (JSON.parse(themeTemplatesOpt.optionValue) as string[])
      : [];

    for (const id of themeTemplatesList) {
      if (!byId.has(id)) {
        const [t, s] = id.includes('//') ? id.split('//') : [id, 'index'];
        byId.set(id, {
          id,
          slug: s ?? 'index',
          theme: t ?? '',
          source: 'theme',
        });
      }
    }

    let list = Array.from(byId.values());

    if (wp_id != null) {
      list = list.filter((x) => x.wp_id === wp_id);
    }
    if (area) {
      list = list.filter((x) => x.area === area);
    }
    if (post_type) {
      list = list.filter((x) => x.post_type === post_type);
    }

    list.sort((a, b) => a.id.localeCompare(b.id));

    return {
      templates: list,
      items: list,
      total: list.length,
    };
  }
}
