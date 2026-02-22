import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已有頁面，slug 為 {string}', async function (this: CustomWorld, slug: string) {
  let authorId = this.ids.values().next().value as string | undefined;
  if (!authorId) {
    const user = await this.prisma.user.upsert({
      where: { username: 'SlugAuthor' },
      update: {},
      create: {
        username: 'SlugAuthor',
        email: 'slugauthor@test.com',
        slug: 'slugauthor',
        displayName: 'SlugAuthor',
        passwordHash: 'hashed_password_placeholder',
        roles: ['AUTHOR'],
      },
    });
    authorId = user.id;
    this.ids.set('SlugAuthor', user.id);
  }

  await this.prisma.post.create({
    data: {
      authorId,
      title: slug,
      slug,
      status: 'PUBLISH',
      type: 'PAGE',
      publishedAt: new Date(),
      createdAt: new Date(),
    },
  });
});
