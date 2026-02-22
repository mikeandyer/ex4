import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有 {int} 位用戶', async function (this: CustomWorld, count: number) {
  for (let i = 1; i <= count; i++) {
    const username = `bulkuser${i}`;
    const user = await this.prisma.user.upsert({
      where: { username },
      update: {},
      create: {
        username,
        email: `${username}@test.com`,
        slug: username,
        displayName: `Bulk User ${i}`,
        passwordHash: 'hashed_password_placeholder',
        roles: ['SUBSCRIBER'],
      },
    });
    this.ids.set(username, user.id);
  }
});
