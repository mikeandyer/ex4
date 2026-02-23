import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有用戶 {string}，無已發布文章', async function (this: CustomWorld, param1: string) {
  const username = `usr-${param1.toLowerCase().replace(/[^a-z0-9-]/g, '-')}`;
  const user = await this.prisma.user.upsert({
    where: { username },
    update: {},
    create: {
      username,
      email: `${username}@test.com`,
      slug: username,
      displayName: param1,
      passwordHash: 'x',
      roles: ['SUBSCRIBER'],
    },
  });
  this.ids.set(param1, user.id);
});
