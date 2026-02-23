import { PrismaClient } from '@generated/prisma';

export interface ResolveParentTemplatePartCommand {
  parent_template_part_id: string;
}

export interface ResolveParentTemplatePartResult {
  wp_id?: number | null;
  database_id?: number | null;
}

export class ResolveParentTemplatePartService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: ResolveParentTemplatePartCommand): Promise<ResolveParentTemplatePartResult> {
    const id = command.parent_template_part_id ?? command['parent_template_part_id'];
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
        const wpIdStr = metaMap.get('_template_wp_id');
        const wpId = wpIdStr ? parseInt(wpIdStr, 10) : undefined;
        return { wp_id: wpId, database_id: wpId };
      }
    }

    if (id.includes('//')) {
      const [theme] = id.split('//');
      const themeExists = await this.prisma.theme.findUnique({ where: { id: theme } });
      if (themeExists) {
        return { wp_id: null, database_id: null };
      }
    }

    throw new Error('template part not found');
  }
}
