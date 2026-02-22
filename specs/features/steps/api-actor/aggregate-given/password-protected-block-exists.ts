import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有以下密碼保護區塊：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    const authorId = this.ids.get(row['author']);
    if (!authorId) throw new Error(`找不到作者 '${row['author']}' 的 ID，請先建立用戶`);

    const status = row['status'] ?? 'DRAFT';

    const post = await this.prisma.post.create({
      data: {
        authorId,
        title: row['title'] ?? 'Untitled',
        slug: row['title']?.toLowerCase().replace(/\s+/g, '-') ?? 'untitled',
        content: row['content'] ?? null,
        status: status as any,
        type: 'WP_BLOCK' as any,
        password: row['password'] ?? null,
        publishedAt: status === 'PUBLISH' ? new Date() : null,
        createdAt: new Date(),
        updatedAt: new Date(),
      },
    });

    if (row['id']) {
      this.ids.set(row['id'], post.id);
    }
  }
});
