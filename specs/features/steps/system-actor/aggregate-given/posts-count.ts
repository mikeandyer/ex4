import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid } from '../helpers/post-given-helper';

Given('系統中有 {int} 篇文章', async function (this: CustomWorld, count: number) {
  const firstUserId = (await this.prisma.user.findFirst())?.id;
  if (!firstUserId) throw new Error('No user exists');

  for (let i = 0; i < count; i++) {
    const ref = `POST-${String(i + 1).padStart(3, '0')}`;
    const explicitId = postRefToUuid(ref);

    await this.prisma.post.upsert({
      where: { id: explicitId },
      update: {},
      create: {
        id: explicitId,
        authorId: firstUserId,
        title: `Post ${i + 1}`,
        slug: `post-${i + 1}`,
        type: 'POST',
        format: 'STANDARD',
        commentStatus: 'OPEN',
        pingStatus: 'OPEN',
      },
    });

    this.ids.set(ref, explicitId);
  }
});
