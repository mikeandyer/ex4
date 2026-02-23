import { PrismaClient } from '@generated/prisma';

export interface QueryTemplatePartRevisionListCommand {
  parent_wp_id?: number;
  page?: number;
  per_page?: number;
  context?: string;
}

export class QueryTemplatePartRevisionListService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: QueryTemplatePartRevisionListCommand): Promise<unknown> {
    const parentWpId = cmd.parent_wp_id;
    const page = cmd.page ?? 1;
    let perPage = cmd.per_page ?? 10;
    const context = cmd.context ?? 'view';
    if (perPage > 100) throw new Error('per_page must not exceed 100');
    if (perPage < 1) perPage = 10;
    if (!['view', 'edit', 'embed'].includes(context)) throw new Error('invalid context');
    const metaRecord = await this.prisma.postMeta.findFirst({
      where: { metaKey: '_template_wp_id', metaValue: String(parentWpId) },
    });
    if (!metaRecord) throw new Error('template part not found');
    const parent = await this.prisma.post.findUnique({
      where: { id: metaRecord.postId },
    });
    if (!parent || parent.type !== 'WP_TEMPLATE_PART') throw new Error('template part not found');
    const total = await this.prisma.post.count({
      where: { parentId: parent.id, type: 'REVISION' },
    });
    const revisions = await this.prisma.post.findMany({
      where: { parentId: parent.id, type: 'REVISION' },
      orderBy: { createdAt: 'desc' },
      skip: (page - 1) * perPage,
      take: perPage,
    });
    const items = revisions.map((r) => this.serializeRevision(r, parent.id, context));
    const totalPages = total === 0 ? 0 : Math.ceil(total / perPage);
    return { items, total, total_pages: totalPages, page, per_page: perPage };
  }

  private serializeRevision(
    r: { id: string; slug: string; title: string | null; content: string | null; authorId: string; createdAt: Date; updatedAt: Date },
    parentId: string,
    context: string,
  ): Record<string, unknown> {
    const titleStr = r.title ?? '';
    const contentStr = r.content ?? '';
    if (context === 'embed') {
      return { id: r.id, author: r.authorId, date: r.createdAt.toISOString(), parent: parentId };
    }
    const base: Record<string, unknown> = {
      id: r.id,
      parent: parentId,
      slug: r.slug,
      guid: r.id,
      author: r.authorId,
      date: r.createdAt.toISOString(),
      date_gmt: r.createdAt.toISOString(),
      modified: r.updatedAt.toISOString(),
      modified_gmt: r.updatedAt.toISOString(),
    };
    if (context === 'edit') {
      base['title'] = { raw: titleStr, rendered: titleStr };
      base['content'] = { raw: contentStr, rendered: contentStr };
    } else {
      base['title'] = { rendered: titleStr };
      base['content'] = { rendered: contentStr };
    }
    return base;
  }
}
