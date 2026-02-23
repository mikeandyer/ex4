import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有媒體 {string}，file {string}，作者 {string}，mimeType {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  const explicitId = attachmentRefToUuid(param1);
  const authorId = this.ids.get(param3) ?? (await this.prisma.user.findFirst())?.id;
  if (!authorId) throw new Error('No user exists');
  const slug = `${param1.toLowerCase()}-${(param2 ?? param1).replace(/\.[^/.]+$/, '')}`.replace(/\s+/g, '-');
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { title: param2 ?? 'Media', slug, mimeType: param4 },
    create: { id: explicitId, authorId, title: param2 ?? 'Media', slug, type: 'ATTACHMENT', format: 'STANDARD', commentStatus: 'OPEN', pingStatus: 'OPEN', mimeType: param4 },
  });
  await this.prisma.postMeta.upsert({
    where: { postId_metaKey: { postId: post.id, metaKey: '_wp_attached_file' } },
    update: { metaValue: param2 },
    create: { id: crypto.randomUUID(), postId: post.id, metaKey: '_wp_attached_file', metaValue: param2 },
  });
  this.ids.set(param1, post.id);
});
