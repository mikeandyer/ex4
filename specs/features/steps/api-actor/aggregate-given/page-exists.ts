import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

function symbolIdToUuid(symbolicId: string): string {
  const match = symbolicId.match(/(\d+)$/);
  if (!match) return symbolicId;
  const num = parseInt(match[1]);
  return `00000000-0000-4000-8000-${String(num).padStart(12, '0')}`;
}

Given('系統中有以下頁面：', async function (this: CustomWorld, table: DataTable) {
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

    const status = row['status'] ?? 'DRAFT';
    const slug = row['slug'] ?? row['title']?.toLowerCase().replace(/\s+/g, '-') ?? 'untitled-page';

    const parentId = row['parent'] ? (this.ids.get(row['parent']) ?? null) : null;

    const publishedAt = row['date']
      ? new Date(row['date'])
      : status === 'PUBLISH'
        ? new Date()
        : null;

    const updatedAt = row['modified'] ? new Date(row['modified']) : new Date();

    const deterministicId = row['id'] ? symbolIdToUuid(row['id']) : undefined;

    if (deterministicId && row['id']) {
      this.ids.set(row['id'], deterministicId);
    }

    const page = await this.prisma.post.create({
      data: {
        ...(deterministicId ? { id: deterministicId } : {}),
        authorId,
        title: row['title'] ?? 'Untitled Page',
        slug,
        content: row['content'] ?? null,
        excerpt: row['excerpt'] ?? null,
        status: status as any,
        type: 'PAGE',
        parentId,
        menuOrder: row['menu_order'] ? parseInt(row['menu_order']) : 0,
        template: row['template'] ?? '',
        commentStatus: (row['comment_status']?.toUpperCase() as any) ?? 'OPEN',
        pingStatus: (row['ping_status']?.toUpperCase() as any) ?? 'OPEN',
        publishedAt,
        createdAt: publishedAt ?? new Date(),
        updatedAt,
      },
    });

    if (row['id'] && !deterministicId) {
      this.ids.set(row['id'], page.id);
    }
  }
});
