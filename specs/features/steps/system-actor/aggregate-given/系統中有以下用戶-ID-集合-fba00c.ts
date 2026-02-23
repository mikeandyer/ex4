import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下用戶 ID 集合：', async function (this: CustomWorld, table: DataTable) {
  const userIds: string[] = [];
  for (const row of table.hashes()) {
    const key = row['key'] ?? row['id'];
    const username = row['username'] ?? row['name']?.toLowerCase().replace(/\s+/g, '') ?? `user-${key}`;
    const slug = row['slug'] ?? username;
    const email = row['email'] ?? `${slug}@example.com`;
    const user = await this.prisma.user.upsert({
      where: { username },
      update: {
        displayName: row['name'] ?? username,
        slug,
        email,
        ...(row['registered_date'] && { registeredAt: new Date(row['registered_date']) }),
      },
      create: {
        username,
        email,
        slug,
        displayName: row['name'] ?? username,
        passwordHash: 'hashed',
        roles: ['SUBSCRIBER'],
        ...(row['registered_date'] && { registeredAt: new Date(row['registered_date']) }),
      },
    });
    if (key) this.ids.set(key, user.id);
    userIds.push(user.id);
  }
  this.memo.set('paginatedUserIds', userIds);
});
