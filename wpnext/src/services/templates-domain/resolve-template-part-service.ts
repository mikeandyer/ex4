import { PrismaClient } from '@generated/prisma';

export interface ResolveTemplatePartCommand {
  template_part_id: string;
}

export interface ResolveTemplatePartResult {
  id: string;
  slug: string;
  theme: string;
  type: string;
  source?: string;
  area?: string;
  status?: string;
  has_theme_file?: boolean;
}

export class ResolveTemplatePartService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ResolveTemplatePartCommand): Promise<ResolveTemplatePartResult> {
    const id = command.template_part_id ?? command['template_part_id'];
    if (!id || String(id).trim() === '') {
      throw new Error('template part not found');
    }

    const metaRecord = await this.prisma.postMeta.findFirst({
      where: { metaKey: '_wp_template_id', metaValue: id },
    });

    if (metaRecord) {
      const post = await this.prisma.post.findUnique({
        where: { id: metaRecord.postId },
        include: { meta: true },
      });
      if (post && (post as { type?: string }).type === 'WP_TEMPLATE_PART') {
        const metaMap = new Map(
          (post as { meta?: { metaKey: string; metaValue: string }[] }).meta?.map((m) => [m.metaKey, m.metaValue]) ?? [],
        );
        const compoundId = metaMap.get('_wp_template_id') ?? post.id;
        const theme = metaMap.get('_template_theme') ?? '';
        const source = metaMap.get('_template_source') ?? 'custom';
        const area = metaMap.get('area') ?? undefined;
        const hasThemeFile = metaMap.get('_template_has_theme_file') === 'true';

        return {
          id: compoundId,
          slug: post.slug,
          theme,
          type: 'wp_template_part',
          source,
          area,
          status: post.status.toLowerCase(),
          has_theme_file: hasThemeFile,
        };
      }
    }

    if (id.includes('//')) {
      const [theme, slug] = id.split('//');
      const themeExists = await this.prisma.theme.findUnique({ where: { id: theme } });
      if (themeExists) {
        return {
          id,
          slug: slug ?? '',
          theme,
          type: 'wp_template_part',
          source: 'theme',
          has_theme_file: true,
        };
      }
    }

    throw new Error('template part not found');
  }
}
