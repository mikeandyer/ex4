import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中已有用戶，slug 為 {string}', async function (this: CustomWorld, slug: string) {
  const user = await this.prisma.user.upsert({
    where: { slug },
    update: {},
    create: {
      username: `existing-${slug}`,
      email: `${slug}@test.com`,
      slug,
      displayName: slug,
      passwordHash: 'hashed_password_placeholder',
      roles: ['SUBSCRIBER'],
    },
  });
  this.ids.set(slug, user.id);
});
