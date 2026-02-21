import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下密碼保護頁面：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    let authorId = this.ids.get(row['author']);
    if (!authorId) {
      const user = await this.prisma.user.upsert({
        where: { username: row['author'] },
        update: {},
        create: {
          username: row['author'],
          email: `${row['author'].toLowerCase()}@test.com`,
          slug: row['author'].toLowerCase(),
          displayName: row['author'],
          passwordHash: 'hashed_password_placeholder',
          roles: ['AUTHOR'],
        },
      });
      authorId = user.id;
      this.ids.set(row['author'], user.id);
    }

    const status = row['status'] ?? 'PUBLISH';
    const slug = row['title']?.toLowerCase().replace(/\s+/g, '-') ?? 'protected-page';

    const page = await this.prisma.post.create({
      data: {
        authorId,
        title: row['title'] ?? 'Protected Page',
        slug,
        status: status as any,
        type: 'PAGE',
        password: row['password'],
        publishedAt: status === 'PUBLISH' ? new Date() : null,
        createdAt: new Date(),
      },
    });

    if (row['id']) {
      this.ids.set(row['id'], page.id);
    }
  }
});
