import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 有以下文章：', async function (this: CustomWorld, userName: string, table: DataTable) {
  const userId = this.ids.get(userName);
  if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID，請先建立用戶`);

  for (const row of table.hashes()) {
    const post = await this.prisma.post.create({
      data: {
        authorId: userId,
        title: row['title'] ?? 'Untitled',
        status: (row['status'] ?? 'DRAFT') as 'DRAFT' | 'PUBLISH',
        type: 'POST',
        slug: row['title'] ? row['title'].toLowerCase().replace(/\s+/g, '-') : `post-${Date.now()}`,
        content: '',
        excerpt: '',
        format: 'STANDARD',
        commentStatus: 'OPEN',
        pingStatus: 'OPEN',
      },
    });
    if (row['id']) {
      this.ids.set(row['id'], post.id);
    }
  }
});
