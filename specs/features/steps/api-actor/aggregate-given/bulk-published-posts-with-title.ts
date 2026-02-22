import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有 {int} 篇已發布文章，標題皆包含 {string}', async function (this: CustomWorld, count: number, keyword: string) {
  const authorId = this.ids.values().next().value;
  if (!authorId) {
    // 建立一個預設用戶
    const user = await this.prisma.user.create({
      data: {
        username: 'bulk-author',
        email: 'bulk-author@test.com',
        slug: 'bulk-author',
        passwordHash: 'hashed_password_placeholder',
        roles: ['SUBSCRIBER'],
      },
    });
    this.ids.set('bulk-author', user.id);

    for (let i = 0; i < count; i++) {
      await this.prisma.post.create({
        data: {
          authorId: user.id,
          title: `${keyword} Post ${i + 1}`,
          slug: `${keyword.toLowerCase()}-post-${i + 1}`,
          status: 'PUBLISH',
          publishedAt: new Date(Date.now() - i * 86400000),
        },
      });
    }
  } else {
    for (let i = 0; i < count; i++) {
      await this.prisma.post.create({
        data: {
          authorId,
          title: `${keyword} Post ${i + 1}`,
          slug: `${keyword.toLowerCase()}-post-${i + 1}`,
          status: 'PUBLISH',
          publishedAt: new Date(Date.now() - i * 86400000),
        },
      });
    }
  }
});
