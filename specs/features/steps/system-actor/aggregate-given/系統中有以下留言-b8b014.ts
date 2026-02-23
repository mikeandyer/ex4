import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  approve: 'APPROVE',
  hold: 'HOLD',
  spam: 'SPAM',
  trash: 'TRASH',
};

const typeMap: Record<string, string> = {
  comment: 'COMMENT',
  pingback: 'PINGBACK',
  trackback: 'TRACKBACK',
};

Given('系統中有以下留言：', async function (this: CustomWorld, table: DataTable) {
  const rows = table.hashes();
  for (const row of rows) {
    const postDbId = this.ids.get(row['post']) ?? row['post'];
    const authorDbId = row['author'] ? (this.ids.get(row['author']) ?? null) : null;
    const parentDbId = row['parent'] && row['parent'] !== '0' ? (this.ids.get(row['parent']) ?? null) : null;
    const status = statusMap[row['status']?.toLowerCase()] ?? row['status']?.toUpperCase() ?? 'APPROVE';
    const type = typeMap[row['type']?.toLowerCase()] ?? row['type']?.toUpperCase() ?? 'COMMENT';

    let deterministicId: string | undefined;
    const refId = row['id'];
    if (refId) {
      const numMatch = refId.match(/(\d+)$/);
      if (numMatch) {
        deterministicId = `00000000-0000-0000-0002-${String(parseInt(numMatch[1], 10)).padStart(12, '0')}`;
      }
    }

    const comment = await this.prisma.comment.create({
      data: {
        ...(deterministicId ? { id: deterministicId } : {}),
        postId: postDbId,
        authorId: authorDbId,
        authorName: row['author_name'] ?? row['author'] ?? '',
        authorEmail: row['author_email'] ?? '',
        authorUrl: row['author_url'] ?? '',
        content: row['content'] ?? '',
        status: status as any,
        type: type as any,
        parentId: parentDbId,
        createdAt: row['date'] ? new Date(row['date']) : new Date(),
        createdAtGmt: row['date'] ? new Date(row['date']) : new Date(),
      },
    });
    if (refId) this.ids.set(refId, comment.id);
  }
});
