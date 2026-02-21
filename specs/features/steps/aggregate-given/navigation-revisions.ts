import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('導航 {string} 有以下修訂版本：', async function (this: CustomWorld, navId: string, table: DataTable) {
  const parentDbId = this.ids.get(navId);
  if (!parentDbId) throw new Error(`找不到導航 '${navId}' 的 ID`);

  const rows = table.hashes();

  for (const row of rows) {
    const authorName = row['author'] ?? 'system_author';
    let authorId = this.ids.get(authorName);
    if (!authorId) {
      const user = await this.prisma.user.upsert({
        where: { username: authorName },
        update: {},
        create: {
          username: authorName,
          email: `${authorName.toLowerCase()}@test.com`,
          slug: authorName.toLowerCase(),
          displayName: authorName,
          passwordHash: 'hashed_password_placeholder',
          roles: ['ADMINISTRATOR'],
        },
      });
      authorId = user.id;
      this.ids.set(authorName, user.id);
    }

    const createdAt = row['date'] ? new Date(row['date']) : new Date();

    const revision = await this.prisma.post.create({
      data: {
        authorId,
        title: row['title'] ?? 'Navigation',
        content: row['content'] ?? null,
        slug: `${parentDbId}-revision-v${row['id'] ?? Date.now()}`,
        status: 'INHERIT',
        type: 'REVISION',
        parentId: parentDbId,
        createdAt,
        updatedAt: createdAt,
      },
    });

    if (row['id']) this.ids.set(row['id'], revision.id);
  }
});
