import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有用戶 {string}，username {string}，roles [{string}]', async function (this: CustomWorld, param1: string, param2: string, param3: string) {
  const ROLE_MAP: Record<string, string> = { administrator: 'ADMINISTRATOR', editor: 'EDITOR', author: 'AUTHOR', contributor: 'CONTRIBUTOR', subscriber: 'SUBSCRIBER' };
  const username = param2 ?? param1;
  const role = ROLE_MAP[param3?.toLowerCase() ?? ''] ?? 'SUBSCRIBER';
  const roles = [role];
  const user = await this.prisma.user.upsert({
    where: { username },
    update: { roles: roles as any, displayName: username, slug: username.toLowerCase() },
    create: {
      username,
      email: `${username.toLowerCase()}@test.com`,
      slug: username.toLowerCase(),
      displayName: username,
      passwordHash: 'x',
      roles: roles as any,
    },
  });
  this.ids.set(param1, user.id);
});
