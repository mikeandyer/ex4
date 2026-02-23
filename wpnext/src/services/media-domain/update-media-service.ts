import { PrismaClient } from '@generated/prisma';

export interface UpdateMediaCommand {
  mediaId: string;
  title?: string;
  altText?: string;
  caption?: string;
  post?: string | number;
  commentStatus?: string;
  key?: string;
  value?: string;
  meta?: Record<string, string>;
}

export interface UpdateMediaResult {
  id: string;
}

export class UpdateMediaService {
  constructor(private readonly prisma: PrismaClient) {}

  async execute(cmd: UpdateMediaCommand): Promise<UpdateMediaResult> {
    const mediaId = cmd.mediaId;
    const media = await this.prisma.post.findUnique({ where: { id: mediaId } });
    if (!media || media.type !== 'ATTACHMENT') {
      throw new Error('media not found');
    }

    const hasTitle = cmd.title != null;
    const hasAltText = cmd.altText != null;
    const hasCaption = cmd.caption != null;
    const hasPost = cmd.post != null;
    const hasCommentStatus = cmd.commentStatus != null;
    const hasKeyValue = cmd.key != null && cmd.value != null;
    const hasMeta = cmd.meta && Object.keys(cmd.meta).length > 0;
    if (!hasTitle && !hasAltText && !hasCaption && !hasPost && !hasCommentStatus && !hasKeyValue && !hasMeta) {
      throw new Error('no fields to update');
    }

    try {
      const postData: Record<string, unknown> = {};
      if (cmd.title != null) postData.title = cmd.title;
      if (cmd.caption != null) postData.excerpt = cmd.caption;
      if (cmd.post != null) {
        const p = cmd.post;
        postData.parentId = p === 0 || p === '0' ? null : p;
      }
      if (cmd.commentStatus != null) {
        const cs = String(cmd.commentStatus).toUpperCase();
        postData.commentStatus = cs === 'OPEN' ? 'OPEN' : cs === 'CLOSED' ? 'CLOSED' : cmd.commentStatus;
      }
      if (Object.keys(postData).length > 0) {
        await this.prisma.post.update({
          where: { id: mediaId },
          data: postData as any,
        });
      }

      if (cmd.altText != null) {
        await this.prisma.postMeta.upsert({
          where: { postId_metaKey: { postId: mediaId, metaKey: '_wp_attachment_image_alt' } },
          create: { postId: mediaId, metaKey: '_wp_attachment_image_alt', metaValue: cmd.altText },
          update: { metaValue: cmd.altText },
        });
      }

      if (cmd.key != null && cmd.value != null) {
        await this.prisma.postMeta.upsert({
          where: { postId_metaKey: { postId: mediaId, metaKey: cmd.key } },
          create: { postId: mediaId, metaKey: cmd.key, metaValue: cmd.value },
          update: { metaValue: cmd.value },
        });
      }

      if (cmd.meta && Object.keys(cmd.meta).length > 0) {
        for (const [metaKey, metaValue] of Object.entries(cmd.meta)) {
          await this.prisma.postMeta.upsert({
            where: { postId_metaKey: { postId: mediaId, metaKey } },
            create: { postId: mediaId, metaKey, metaValue },
            update: { metaValue },
          });
        }
      }
    } catch (e) {
      if (e && typeof e === 'object' && 'code' in e && (e as { code: string }).code === 'P2025') {
        throw new Error('media not found');
      }
      throw e;
    }

    return { id: mediaId };
  }
}
