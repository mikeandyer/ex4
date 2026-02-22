import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有用戶 {string}，username {string}，name {string}，description {string}', async function (this: CustomWorld, param1: string, param2: string, param3: string, param4: string) {
  const ROLE_MAP = { administrator: 'ADMINISTRATOR', editor: 'EDITOR', author: 'AUTHOR', contributor: 'CONTRIBUTOR', subscriber: 'SUBSCRIBER' };
  const username = param2 ?? param1;
  const roles = param3 ? [ROLE_MAP[(param3 || 'subscriber').toLowerCase()] ?? 'SUBSCRIBER'] : ['SUBSCRIBER'];
  const user = await this.prisma.user.upsert({
    where: { username },
    update: { displayName: param3 ?? username, slug: (param4 ?? username).toLowerCase(), roles },
    create: { username, email: `${username.toLowerCase()}@test.com`, slug: (param4 ?? username).toLowerCase(), displayName: param3 ?? username, passwordHash: 'x', roles },
  });
  this.ids.set(param1, user.id);

});
