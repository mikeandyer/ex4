import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('全域樣式 {string} 有以下修訂版本：', async function (this: CustomWorld, gsId: string, table: DataTable) {
  const parentDbId = this.ids.get(gsId);
  if (!parentDbId) throw new Error(`找不到全域樣式 '${gsId}' 的 ID`);

  const rows = table.hashes();
  for (const row of rows) {
    let authorId = this.ids.get(row['author']);
    if (!authorId) {
      // Upsert author user when not previously authenticated in this scenario
      const authorUser = await this.prisma.user.upsert({
        where: { username: row['author'] },
        update: {},
        create: {
          username: row['author'],
          email: `${row['author'].toLowerCase()}@test.com`,
          slug: row['author'].toLowerCase(),
          passwordHash: 'x',
          roles: ['ADMINISTRATOR'],
        },
      });
      authorId = authorUser.id;
      this.ids.set(row['author'], authorId);
    }

    const revision = await this.prisma.post.create({
      data: {
        authorId,
        parentId: parentDbId,
        title: row['title'] ?? 'Global Styles Revision',
        slug: `global-styles-revision-${row['id'] ?? Date.now()}`,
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
