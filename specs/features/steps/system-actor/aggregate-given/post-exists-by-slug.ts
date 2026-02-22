import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid } from '../helpers/post-given-helper';

Given('系統中有文章 {string}，slug {string}', async function (this: CustomWorld, postIdRef: string, slug: string) {
  const explicitId = postRefToUuid(postIdRef);
  const firstUserId = (await this.prisma.user.findFirst())?.id;
  if (!firstUserId) throw new Error('No user exists');

  const post = await this.prisma.post.upsert({
    where: { id: explicitId },
    update: { slug },
    create: {
      id: explicitId,
      authorId: firstUserId,
      title: 'Post',
      slug,
      type: 'POST',
      format: 'STANDARD',
      commentStatus: 'OPEN',
      pingStatus: 'OPEN',
    },
  });

  this.ids.set(postIdRef, post.id);
});
