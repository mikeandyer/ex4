import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下導航：', async function (this: CustomWorld, table: DataTable) {
  const statusMap: Record<string, string> = {
    'PUBLISH': 'PUBLISH', 'DRAFT': 'DRAFT', 'PRIVATE': 'PRIVATE',
    'TRASH': 'TRASH', 'AUTO_DRAFT': 'AUTO_DRAFT', 'PENDING': 'PENDING',
  };

  const rows = [...table.hashes()].sort((a, b) => {
    const numA = parseInt(a['id']?.replace(/\D/g, '') ?? '0') || 0;
    const numB = parseInt(b['id']?.replace(/\D/g, '') ?? '0') || 0;
    return numA - numB;
  });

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

    const status = statusMap[row['status']] ?? (row['status'] ? row['status'].toUpperCase() : 'DRAFT');

    const post = await this.prisma.post.create({
      data: {
        authorId,
        title: row['title'] ?? 'Untitled Navigation',
        slug: row['slug'] ?? (row['title'] ?? 'untitled').toLowerCase().replace(/\s+/g, '-'),
        content: row['content'] ?? null,
        status: status as any,
        type: 'WP_NAVIGATION',
        publishedAt: row['date'] ? new Date(row['date']) : (status === 'PUBLISH' ? new Date() : null),
        createdAt: row['date'] ? new Date(row['date']) : new Date(),
        updatedAt: row['modified'] ? new Date(row['modified']) : new Date(),
      },
    });

    if (row['id']) this.ids.set(row['id'], post.id);
    if (row['title']) this.ids.set(row['title'], post.id);
  }
});
