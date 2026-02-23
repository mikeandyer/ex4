import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有用戶 {string}，username {string}，slug {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  const username = param2 ?? param1;
  const slug = param3;
  const user = await this.prisma.user.upsert({
    where: { username },
    update: { slug, displayName: username },
    create: {
      username,
      email: `${username.toLowerCase()}@test.com`,
      slug,
      displayName: username,
      passwordHash: 'x',
      roles: ['SUBSCRIBER'],
    },
  });
  this.ids.set(param1, user.id);
});
