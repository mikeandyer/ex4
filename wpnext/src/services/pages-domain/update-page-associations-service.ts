import { PrismaClient } from '@generated/prisma';

export interface UpdatePageAssociationsCommand {
  pageId: string;
  featured_media?: string | number;
  featuredMedia?: string;
  meta?: Record<string, string>;
  table?: { rows: () => string[][] };
}

export class UpdatePageAssociationsService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(command: UpdatePageAssociationsCommand): Promise<void> {
    const pageId = command.pageId;
    if (!pageId) throw new Error('page not found');

    const page = await this.prisma.post.findUnique({
      where: { id: pageId, type: 'PAGE' },
    });
    if (!page) throw new Error('page not found');

    const featuredMedia = command.featured_media ?? command.featuredMedia;
    if (featuredMedia !== undefined) {
      if (typeof featuredMedia === 'number') {
        if (featuredMedia === 0) {
          await this.prisma.post.update({
            where: { id: pageId },
            data: { featuredMediaId: null },
          });
        } else {
          const attachment = await this.prisma.post.findFirst({
            where: { id: String(featuredMedia), type: 'ATTACHMENT' },
          });
          if (!attachment) throw new Error('invalid attachment id');
          await this.prisma.post.update({
            where: { id: pageId },
            data: { featuredMediaId: attachment.id },
          });
        }
      } else {
        const attachment = await this.prisma.post.findFirst({
          where: { id: featuredMedia, type: 'ATTACHMENT' },
        });
        if (!attachment) throw new Error('invalid attachment id');
        await this.prisma.post.update({
          where: { id: pageId },
          data: { featuredMediaId: attachment.id },
        });
      }
    } else if (featuredMedia === undefined) {
      await this.prisma.post.update({
        where: { id: pageId },
        data: { featuredMediaId: null },
      });
    }

    let meta: Record<string, string> | undefined = command.meta;
    if (command.table) {
      const tbl = command.table as { hashes?: () => Record<string, string>[]; raw?: () => string[][] };
      if (typeof tbl.hashes === 'function') {
        const hashes = tbl.hashes();
        meta = {};
        for (const row of hashes) {
          const k = row['key'] ?? row['meta_key'];
          const v = row['value'] ?? row['meta_value'];
          if (k) meta[k.trim()] = String(v ?? '').trim();
        }
      } else if (typeof tbl.raw === 'function') {
        const rows = tbl.raw();
        const header = rows[0] ?? [];
        const keyIdx = header.indexOf('key');
        const valueIdx = header.indexOf('value');
        if (keyIdx >= 0 && valueIdx >= 0) {
          meta = {};
          for (let i = 1; i < rows.length; i++) {
            const row = rows[i];
            meta[String(row[keyIdx] ?? '').trim()] = String(row[valueIdx] ?? '').trim();
          }
        }
      }
    }

    if (meta && Object.keys(meta).length > 0) {
      for (const [metaKey, metaValue] of Object.entries(meta)) {
        await this.prisma.postMeta.upsert({
          where: {
            postId_metaKey: { postId: pageId, metaKey },
          },
          update: { metaValue },
          create: { postId: pageId, metaKey, metaValue },
        });
      }
    }
  }
}
