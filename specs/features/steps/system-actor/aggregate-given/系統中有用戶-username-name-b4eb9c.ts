import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有用戶 {string}，username {string}，name {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  const username = param2 ?? param1;
  const name = param3;
  const user = await this.prisma.user.upsert({
    where: { username },
    update: { displayName: name, slug: username.toLowerCase() },
    create: {
      username,
      email: `${username.toLowerCase()}@test.com`,
      slug: username.toLowerCase(),
      displayName: name,
      passwordHash: 'x',
      roles: ['SUBSCRIBER'],
    },
  });
  this.ids.set(param1, user.id);
});
