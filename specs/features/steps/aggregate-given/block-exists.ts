import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下區塊：', async function (this: CustomWorld, table: DataTable) {
  // Sort rows by id alias number so BLK-001 is created before BLK-002 before BLK-003
  // This ensures createdAt ordering matches the expected id ordering for orderby=id tests
  const rows = [...table.hashes()].sort((a, b) => {
    const numA = parseInt(a['id']?.replace(/\D/g, '') ?? '0') || 0;
    const numB = parseInt(b['id']?.replace(/\D/g, '') ?? '0') || 0;
    return numA - numB;
  });

  for (const row of rows) {
    let authorId = this.ids.get(row['author']);
    if (!authorId) {
      // Auto-create user if not in ids (e.g., unauthenticated scenarios that still need DB records)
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

    const status = row['status'] ?? 'DRAFT';

    const post = await this.prisma.post.create({
      data: {
        authorId,
        title: row['title'] ?? 'Untitled',
        slug: row['slug'] ?? row['title']?.toLowerCase().replace(/\s+/g, '-') ?? 'untitled',
        content: row['content'] ?? null,
        status: status as any,
        type: 'WP_BLOCK' as any,
        publishedAt: row['date'] ? new Date(row['date']) : (status === 'PUBLISH' ? new Date() : null),
        createdAt: row['date'] ? new Date(row['date']) : new Date(),
        updatedAt: row['modified'] ? new Date(row['modified']) : new Date(),
      },
    });

    if (row['id']) {
      this.ids.set(row['id'], post.id);
    }
  }
});
