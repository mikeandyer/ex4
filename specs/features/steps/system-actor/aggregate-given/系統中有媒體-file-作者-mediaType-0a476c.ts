import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { attachmentRefToUuid } from '../helpers/post-given-helper';

const MEDIA_TYPE_TO_MIME: Record<string, string> = {
  image: 'image/jpeg',
  video: 'video/mp4',
  audio: 'audio/mpeg',
  application: 'application/pdf',
};

Given('系統中有媒體 {string}，file {string}，作者 {string}，mediaType {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  const explicitId = attachmentRefToUuid(param1);
  const authorId = this.ids.get(param3) ?? (await this.prisma.user.findFirst())?.id;
  if (!authorId) throw new Error('No user exists');
  const mimeType = MEDIA_TYPE_TO_MIME[param4] ?? 'application/octet-stream';
  const slug = `${param1.toLowerCase()}-${param2.replace(/\.[^/.]+$/, '')}`.replace(/\s+/g, '-');
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { authorId, title: param2, slug, mimeType },
    create: {
      id: explicitId,
      authorId,
      title: param2,
      slug,
      mimeType,
      type: 'ATTACHMENT',
      format: 'STANDARD',
      commentStatus: 'OPEN',
      pingStatus: 'OPEN',
    },
  });
  await this.prisma.postMeta.upsert({
    where: { postId_metaKey: { postId: post.id, metaKey: '_wp_attached_file' } },
    update: { metaValue: param2 },
    create: { id: crypto.randomUUID(), postId: post.id, metaKey: '_wp_attached_file', metaValue: param2 },
  });
  this.ids.set(param1, post.id);
});
