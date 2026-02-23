import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有用戶 {string}，slug {string}', async function (this: CustomWorld, param1: string, param2: string) {
  const slug = param2;
  const baseUsername = `user-${slug}`;
  let username = baseUsername;
  for (let i = 0; ; i++) {
    const existing = await this.prisma.user.findUnique({ where: { username } });
    if (!existing) break;
    username = `${baseUsername}-${i}`;
  }
  const user = await this.prisma.user.upsert({
    where: { slug },
    update: {},
    create: {
      username,
      email: `${slug}-${Date.now()}@test.com`,
      slug,
      displayName: slug,
      passwordHash: 'x',
      roles: ['SUBSCRIBER'],
    },
  });
  this.ids.set(param1, user.id);
});
