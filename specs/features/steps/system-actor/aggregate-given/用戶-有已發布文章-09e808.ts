import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { postRefToUuid } from '../helpers/post-given-helper';

Given('用戶 {string} 有已發布文章', async function (this: CustomWorld, param1: string) {
  const userId = this.ids.get(param1) ?? param1;
  const postId = postRefToUuid('POST-PUB-1');
  await this.prisma.post.upsert({
    where: { id: postId },
    update: { authorId: userId, status: 'PUBLISH' },
    create: {
      id: postId,
      authorId: userId,
      title: 'Published Post',
      slug: 'published-post',
      status: 'PUBLISH',
      type: 'POST',
      format: 'STANDARD',
      commentStatus: 'OPEN',
      pingStatus: 'OPEN',
    },
  });
});
