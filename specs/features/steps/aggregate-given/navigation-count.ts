import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有 {int} 個已發布導航', async function (this: CustomWorld, count: number) {
  let authorId = this.ids.get('system_author');
  if (!authorId) {
    const user = await this.prisma.user.upsert({
      where: { username: 'system_author' },
      update: {},
      create: {
        username: 'system_author',
        email: 'system_author@test.com',
        slug: 'system-author',
        displayName: 'System Author',
        passwordHash: 'hashed_password_placeholder',
        roles: ['ADMINISTRATOR'],
      },
    });
    authorId = user.id;
    this.ids.set('system_author', user.id);
  }

  for (let i = 1; i <= count; i++) {
    await this.prisma.post.create({
      data: {
        authorId,
        title: `Navigation ${i}`,
        slug: `navigation-${i}`,
        status: 'PUBLISH',
        type: 'WP_NAVIGATION',
        publishedAt: new Date(),
      },
    });
  }
});
