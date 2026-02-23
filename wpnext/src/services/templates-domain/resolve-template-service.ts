import { PrismaClient } from '@generated/prisma';

export interface ResolveTemplateCommand {
  template_id: string;
}

export interface ResolveTemplateResult {
  id: string;
  slug: string;
  theme: string;
  type: string;
  source?: string;
  status?: string;
  has_theme_file?: boolean;
}

export class ResolveTemplateService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ResolveTemplateCommand): Promise<ResolveTemplateResult> {
    const id = command.template_id ?? command['template_id'];
    if (!id || String(id).trim() === '') {
      throw new Error('template not found');
    }

    const metaRecord = await this.prisma.postMeta.findFirst({
      where: { metaKey: '_wp_template_id', metaValue: id },
    });

    if (metaRecord) {
      const post = await this.prisma.post.findUnique({
        where: { id: metaRecord.postId },
        include: { meta: true },
      });
      if (post && (post as { type?: string }).type === 'WP_TEMPLATE') {
        const metaMap = new Map(
          (post as { meta?: { metaKey: string; metaValue: string }[] }).meta?.map((m) => [m.metaKey, m.metaValue]) ?? [],
        );
        const compoundId = metaMap.get('_wp_template_id') ?? post.id;
        const theme = metaMap.get('_template_theme') ?? '';
        const source = metaMap.get('_template_source') ?? 'custom';
        const hasThemeFile = metaMap.get('_template_has_theme_file') === 'true';

        return {
          id: compoundId,
          slug: post.slug,
          theme,
          type: 'wp_template',
          source,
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
          type: 'wp_template',
          source: 'theme',
          has_theme_file: true,
        };
      }
    }

    throw new Error('template not found');
  }
}
