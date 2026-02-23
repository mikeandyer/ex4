import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import {
  postRefToUuid,
  attachmentRefToUuid,
  parsePostAttrs,
  toPrismaPostData,
} from '../helpers/post-given-helper';

Given(
  /^系統中有文章 "([^"]+)"，作者 "([^"]+)"(?:，(.*))?$/,
  async function (this: CustomWorld, postIdRef: string, authorName: string, attrsStr?: string) {
    const authorId = this.ids.get(authorName) ?? authorName;
    const attrs = parsePostAttrs(attrsStr);

    // Ensure attachment exists when featured_media is specified (featured_media_id FK)
    if (attrs.featuredMedia && !this.ids.has(attrs.featuredMedia)) {
      const attachId = attachmentRefToUuid(attrs.featuredMedia);
      const firstUserId = (await this.prisma.user.findFirst())?.id;
      if (firstUserId) {
        await this.prisma.post.upsert({
          where: { id: attachId },
          update: { type: 'ATTACHMENT' as any },
          create: {
            id: attachId,
            authorId: firstUserId,
            title: 'Attachment',
            slug: `attachment-${attrs.featuredMedia}`,
            type: 'ATTACHMENT' as any,
            format: 'STANDARD',
            commentStatus: 'OPEN',
            pingStatus: 'OPEN',
          },
        });
        this.ids.set(attrs.featuredMedia, attachId);
      }
    }

    const explicitId = postRefToUuid(postIdRef);
    const data = toPrismaPostData(authorId, attrs, this.ids) as Record<string, unknown>;
    const postType = (data.type as string) ?? 'POST';

    // Ensure unique slug when creating (slug+type is unique)
    const existingById = await this.prisma.post.findUnique({ where: { id: explicitId } });
    if (!existingById) {
      let slug = (data.slug as string) ?? 'untitled';
      for (let i = 2; ; i++) {
        const conflict = await this.prisma.post.findUnique({
          where: { slug_type: { slug, type: postType as any } },
        });
        if (!conflict) break;
        slug = `${(data.slug as string) ?? 'untitled'}-${i}`;
      }
      data.slug = slug;
    }

    const post = await this.prisma.post.upsert({
      where: { id: explicitId },
      update: { ...data, id: explicitId },
      create: { ...data, id: explicitId },
    });

    this.ids.set(postIdRef, post.id);

    if (attrs.previousStatus) {
      await this.prisma.postMeta.upsert({
        where: {
          postId_metaKey: { postId: post.id, metaKey: '_wp_trash_meta_status' },
        },
        update: { metaValue: attrs.previousStatus },
        create: {
          id: crypto.randomUUID(),
          postId: post.id,
          metaKey: '_wp_trash_meta_status',
          metaValue: attrs.previousStatus,
        },
      });
    }

    if (attrs.categories && attrs.categories.length > 0) {
      for (const catRef of attrs.categories) {
        const termId = this.ids.get(catRef) ?? catRef;
        await this.prisma.termRelationship.upsert({
          where: { postId_termId: { postId: post.id, termId } },
          update: {},
          create: { postId: post.id, termId, sortOrder: 0 },
        });
      }
    }

    if (attrs.meta && Object.keys(attrs.meta).length > 0) {
      for (const [k, v] of Object.entries(attrs.meta)) {
        await this.prisma.postMeta.upsert({
          where: { postId_metaKey: { postId: post.id, metaKey: k } },
          update: { metaValue: v },
          create: {
            id: crypto.randomUUID(),
            postId: post.id,
            metaKey: k,
            metaValue: v,
          },
        });
      }
    }

    if (attrs.comment_count != null) {
      await this.prisma.postMeta.upsert({
        where: { postId_metaKey: { postId: post.id, metaKey: 'comment_count' } },
        update: { metaValue: String(attrs.comment_count) },
        create: {
          id: crypto.randomUUID(),
          postId: post.id,
          metaKey: 'comment_count',
          metaValue: String(attrs.comment_count),
        },
      });
    }
  },
);
