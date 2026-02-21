import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  '草稿': 'DRAFT',
  '待審': 'PENDING',
  '已發布': 'PUBLISH',
  '私密': 'PRIVATE',
  '排程': 'FUTURE',
  '回收桶': 'TRASH',
};

Given('系統中有以下密碼保護文章：', async function (this: CustomWorld, table: DataTable) {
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

    const status = statusMap[row['status']] ?? row['status'] ?? 'PUBLISH';

    const post = await this.prisma.post.create({
      data: {
        authorId,
        title: row['title'] ?? 'Protected Post',
        slug: row['title']?.toLowerCase().replace(/\s+/g, '-') ?? 'protected-post',
        status: status as any,
        password: row['password'],
      },
    });

    if (row['id']) {
      this.ids.set(row['id'], post.id);
    }
  }
});
