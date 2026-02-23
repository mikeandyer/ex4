import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid, commentRefToUuid, attachmentRefToUuid, termRefToUuid } from '../helpers/post-given-helper';

Given('系統中有媒體 {string}，file {string}，作者 {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  const explicitId = attachmentRefToUuid(param1);
  const authorId = this.ids.get(param3) ?? (await this.prisma.user.findFirst())?.id ?? this.ids.values().next().value;
  if (!authorId) throw new Error('No user exists');
  const slug = `${param1.toLowerCase()}-${param2.replace(/\.[^/.]+$/, '')}`.replace(/\s+/g, '-');
  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { authorId, title: param2, slug },
    create: {
      id: explicitId,
      authorId,
      title: param2,
      slug,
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
