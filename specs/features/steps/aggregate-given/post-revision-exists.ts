import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('文章 {string} 有以下修訂版本：', async function (this: CustomWorld, postId: string, table: DataTable) {
  const parentDbId = this.ids.get(postId);
  if (!parentDbId) throw new Error(`找不到文章 '${postId}' 的 ID`);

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

    const revision = await this.prisma.post.create({
      data: {
        authorId,
        parentId: parentDbId,
        title: row['title'] ?? 'Untitled Revision',
        slug: row['slug'] ?? row['title']?.toLowerCase().replace(/\s+/g, '-') ?? 'revision',
        content: row['content'] ?? null,
        excerpt: row['excerpt'] ?? null,
        status: 'INHERIT' as any,
        type: 'REVISION' as any,
        publishedAt: row['date'] ? new Date(row['date']) : new Date(),
        createdAt: row['date'] ? new Date(row['date']) : new Date(),
        updatedAt: row['date'] ? new Date(row['date']) : new Date(),
      },
    });

    if (row['id']) {
      this.ids.set(row['id'], revision.id);
    }
  }
});
