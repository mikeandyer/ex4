import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已有導航，slug 為 {string}', async function (this: CustomWorld, slug: string) {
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

  const post = await this.prisma.post.create({
    data: {
      authorId,
      title: slug,
      slug,
      status: 'DRAFT',
      type: 'WP_NAVIGATION',
    },
  });

  this.ids.set(slug, post.id);
});
