import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下用戶：', async function (this: CustomWorld, dataTable: DataTable) {
  const rows = dataTable.hashes();

  for (const row of rows) {
    const username = row['username'];
    const roles = row['roles'] ? [row['roles'].toUpperCase()] : ['SUBSCRIBER'];
    const slug = row['slug'] ?? username.toLowerCase();
    const email = row['email'] ?? `${username.toLowerCase()}@test.com`;

    const user = await this.prisma.user.upsert({
      where: { username },
      update: {
        displayName: row['name'] ?? username,
        roles,
        slug,
        email,
        ...(row['url'] && { url: row['url'] }),
        ...(row['description'] && { description: row['description'] }),
        ...(row['first_name'] && { firstName: row['first_name'] }),
        ...(row['last_name'] && { lastName: row['last_name'] }),
        ...(row['nickname'] && { nickname: row['nickname'] }),
        ...(row['registered_date'] && { registeredAt: new Date(row['registered_date']) }),
      },
      create: {
        username,
        email,
        slug,
        displayName: row['name'] ?? username,
        passwordHash: 'hashed_password_placeholder',
        roles,
        ...(row['url'] && { url: row['url'] }),
        ...(row['description'] && { description: row['description'] }),
        ...(row['first_name'] && { firstName: row['first_name'] }),
        ...(row['last_name'] && { lastName: row['last_name'] }),
        ...(row['nickname'] && { nickname: row['nickname'] }),
        ...(row['registered_date'] && { registeredAt: new Date(row['registered_date']) }),
      },
    });

    // Store ID mapping using row['id'] if provided, otherwise use username
    if (row['id']) {
      this.ids.set(row['id'], user.id);
    }
    this.ids.set(username, user.id);
  }
});
