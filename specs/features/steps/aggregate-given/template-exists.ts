import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下範本：', async function (this: CustomWorld, table: DataTable) {
  const defaultAuthor = await this.prisma.user.findFirst();
  if (!defaultAuthor) throw new Error('找不到任何用戶，請先建立用戶');
  for (const row of table.hashes()) {
    const post = await this.prisma.post.create({
      data: {
        authorId: defaultAuthor.id,
        title: row['title'] ?? row['slug'],
        slug: row['slug'],
        status: (row['status'] ?? 'publish') as any,
        type: 'WP_TEMPLATE' as any,
        content: row['content'] ?? '',
        excerpt: row['description'] ?? '',
      },
    });
    this.ids.set(row['id'], post.id);
  }
});
