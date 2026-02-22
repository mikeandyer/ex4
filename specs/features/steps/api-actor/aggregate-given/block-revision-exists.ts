import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('區塊 {string} 有以下修訂版本：', async function (this: CustomWorld, blockId: string, table: DataTable) {
  const parentDbId = this.ids.get(blockId);
  if (!parentDbId) throw new Error(`找不到區塊 '${blockId}' 的 ID`);

  const rows = table.hashes();

  for (const row of rows) {
    let authorId = this.ids.get(row['author']);
    if (!authorId) {
      const authorName = row['author'] as string;
      const user = await this.prisma.user.upsert({
        where: { username: authorName },
        update: {},
        create: {
          username: authorName,
          email: `${authorName.toLowerCase()}@test.com`,
          slug: authorName.toLowerCase(),
          displayName: authorName,
          passwordHash: 'hashed_password_placeholder',
          roles: ['AUTHOR'],
        },
      });
      authorId = user.id;
      this.ids.set(authorName, user.id);
    }

    const revision = await this.prisma.post.create({
      data: {
        authorId,
        parentId: parentDbId,
        title: row['title'] ?? 'Untitled Revision',
        slug: row['slug'] ?? row['title']?.toLowerCase().replace(/\s+/g, '-') ?? 'revision',
        content: row['content'] ?? null,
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
