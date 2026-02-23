import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有用戶 {string}，有已發布文章', async function (this: CustomWorld, param1: string) {
  const username = `usr-${param1.toLowerCase().replace(/[^a-z0-9-]/g, '-')}`;
  const user = await this.prisma.user.upsert({
    where: { username },
    update: {},
    create: {
      username,
      email: `${username}@test.com`,
      slug: username,
      displayName: param1,
      passwordHash: 'x',
      roles: ['SUBSCRIBER'],
    },
  });
  this.ids.set(param1, user.id);

  const postNum = parseInt(param1.replace(/[^0-9]/g, '') || '0', 10);
  const postId = `00000000-0000-0000-0002-${String(postNum).padStart(12, '0')}`;
  await this.prisma.post.upsert({
    where: { id: postId },
    update: { status: 'PUBLISH' },
    create: {
      id: postId,
      authorId: user.id,
      title: 'Published Post',
      slug: `post-usr-${param1}`,
      type: 'POST',
      format: 'STANDARD',
      commentStatus: 'OPEN',
      pingStatus: 'OPEN',
      status: 'PUBLISH',
    },
  });
});
