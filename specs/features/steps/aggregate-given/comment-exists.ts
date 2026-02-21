import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  'approve': 'APPROVE',
  'hold': 'HOLD',
  'spam': 'SPAM',
  'trash': 'TRASH',
};

const typeMap: Record<string, string> = {
  'comment': 'COMMENT',
  'pingback': 'PINGBACK',
  'trackback': 'TRACKBACK',
};

Given('系統中有以下留言：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();

  for (const row of rows) {
    const postDbId = this.ids.get(row['post']);
    if (!postDbId) throw new Error(`找不到文章 '${row['post']}' 的 ID`);

    const authorDbId = row['author'] ? (this.ids.get(row['author']) ?? null) : null;
    const parentDbId = row['parent'] && row['parent'] !== '0'
      ? (this.ids.get(row['parent']) ?? null) : null;

    const status = statusMap[row['status']?.toLowerCase()] ?? row['status']?.toUpperCase() ?? 'APPROVE';
    const type = typeMap[row['type']?.toLowerCase()] ?? row['type']?.toUpperCase() ?? 'COMMENT';

    const comment = await this.prisma.comment.create({
      data: {
        postId: postDbId,
        authorId: authorDbId,
        authorName: row['author_name'] ?? row['author'] ?? '',
        authorEmail: row['author_email'] ?? null,
        authorUrl: row['author_url'] ?? null,
        content: row['content'] ?? '',
        status: status as any,
        type: type as any,
        parentId: parentDbId,
        createdAt: row['date'] ? new Date(row['date']) : new Date(),
        createdAtGmt: row['date'] ? new Date(row['date']) : new Date(),
      },
    });

    if (row['id']) {
      this.ids.set(row['id'], comment.id);
    }
  }
});
