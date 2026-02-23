import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有用戶 {string}，username {string}，name {string}，description {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  const username = param2 ?? param1;
  const user = await this.prisma.user.upsert({
    where: { username },
    update: { displayName: param3, description: param4, slug: username.toLowerCase() },
    create: {
      username,
      email: `${username.toLowerCase()}@test.com`,
      slug: username.toLowerCase(),
      displayName: param3,
      description: param4,
      passwordHash: 'x',
      roles: ['SUBSCRIBER'],
    },
  });
  this.ids.set(param1, user.id);
});
