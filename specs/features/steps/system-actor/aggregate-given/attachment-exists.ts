import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { attachmentRefToUuid } from '../helpers/post-given-helper';

Given('系統中有附件 {string}', async function (this: CustomWorld, attachmentId: string) {
  const firstUserId = (await this.prisma.user.findFirst())?.id;
  if (!firstUserId) throw new Error('No user exists');

  const explicitId = attachmentRefToUuid(attachmentId);

  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { type: 'ATTACHMENT' as any },
    create: {
      id: explicitId,
      authorId: firstUserId,
      title: 'Attachment',
      slug: `attachment-${attachmentId}`,
      type: 'ATTACHMENT' as any,
      format: 'STANDARD',
      commentStatus: 'OPEN',
      pingStatus: 'OPEN',
    },
  });

  this.ids.set(attachmentId, post.id);
});
