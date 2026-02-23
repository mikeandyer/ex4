import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有用戶 {string}，username {string}，email {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  const username = param2 ?? param1;
  const email = param3;
  const user = await this.prisma.user.upsert({
    where: { username },
    update: { email, displayName: username, slug: username.toLowerCase() },
    create: {
      username,
      email,
      slug: username.toLowerCase(),
      displayName: username,
      passwordHash: 'x',
      roles: ['SUBSCRIBER'],
    },
  });
  this.ids.set(param1, user.id);
});
