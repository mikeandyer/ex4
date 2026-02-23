import { PrismaClient } from '@generated/prisma';

export interface QueryMergedTemplatePartListCommand {
  area?: string;
}

export interface QueryMergedTemplatePartListResult {
  templateParts: Array<{
    id: string;
    slug: string;
    theme: string;
    source: string;
    area?: string;
  }>;
}

export class QueryMergedTemplatePartListService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryMergedTemplatePartListCommand): Promise<QueryMergedTemplatePartListResult> {
    const { area } = cmd;

    const byId = new Map<string, { id: string; slug: string; theme: string; source: string; area?: string }>();

    const dbParts = await this.prisma.postMeta.findMany({
      where: { metaKey: '_wp_template_id' },
      include: { post: true },
    });

    for (const m of dbParts) {
      const post = m.post as { type?: string };
      if (post?.type !== 'WP_TEMPLATE_PART') continue;
      const compoundId = m.metaValue ?? '';
      const metaList = await this.prisma.postMeta.findMany({
        where: { postId: m.postId },
      });
      const metaMap = new Map(metaList.map((x) => [x.metaKey, x.metaValue]));
      const theme = metaMap.get('_template_theme') ?? (compoundId.includes('//') ? compoundId.split('//')[0] ?? '' : '');
      const source = metaMap.get('_template_source') ?? 'custom';
      const partArea = metaMap.get('area') ?? metaMap.get('_wp_template_part_area') ?? undefined;
      const slug = compoundId.includes('//') ? compoundId.split('//')[1] ?? compoundId : compoundId;
      byId.set(compoundId, { id: compoundId, slug, theme, source, area: partArea ?? undefined });
    }

    const themePartsOpt = await this.prisma.option.findUnique({
      where: { optionName: 'theme_template_parts' },
    });
    const themePartsList: { id: string; area: string }[] = themePartsOpt?.optionValue
      ? (JSON.parse(themePartsOpt.optionValue) as { id: string; area: string }[])
      : [];

    for (const tp of themePartsList) {
      if (!byId.has(tp.id)) {
        const [t, s] = tp.id.includes('//') ? tp.id.split('//') : [tp.id, 'part'];
        byId.set(tp.id, {
          id: tp.id,
          slug: s ?? 'part',
          theme: t ?? '',
          source: 'theme',
          area: tp.area,
        });
      }
    }

    let list = Array.from(byId.values());

    if (area) {
      list = list.filter((x) => x.area === area);
    }

    list.sort((a, b) => a.id.localeCompare(b.id));

    return {
      templateParts: list,
      items: list,
      total: list.length,
    };
  }
}
