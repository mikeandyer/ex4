import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下全域樣式：', async function (this: CustomWorld, table: DataTable) {
  let authorId = this.ids.values().next().value as string | undefined;
  if (!authorId) {
    const sysUser = await this.prisma.user.upsert({
      where: { username: 'system' },
      update: {},
      create: { username: 'system', email: 'system@example.com', slug: 'system', passwordHash: 'x', roles: ['ADMINISTRATOR'] },
    });
    authorId = sysUser.id;
  }

  const rows = table.hashes();
  for (const row of rows) {
    const post = await this.prisma.post.create({
      data: {
        authorId,
        title: row['title'] ?? `Global Styles ${row['id']}`,
        slug: `global-styles-${row['id']}`,
        status: 'PUBLISH' as any,
        type: 'WP_GLOBAL_STYLES' as any,
      },
    });
    if (row['id']) {
      this.ids.set(row['id'], post.id);
    }
  }
});
