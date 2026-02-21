import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  '草稿': 'DRAFT',
  '待審': 'PENDING',
  '已發布': 'PUBLISH',
  '私密': 'PRIVATE',
  '排程': 'FUTURE',
  '回收桶': 'TRASH',
};

const formatMap: Record<string, string> = {
  '標準': 'STANDARD',
  '旁白': 'ASIDE',
  '聊天': 'CHAT',
  '相簿': 'GALLERY',
  '連結': 'LINK',
  '圖片': 'IMAGE',
  '引言': 'QUOTE',
  '狀態': 'STATUS',
  '影片': 'VIDEO',
  '音訊': 'AUDIO',
};

Given('系統中有以下文章：', async function (this: CustomWorld, table: DataTable) {
  // Sort rows by id alias number so POST-001 is created before POST-002 before POST-003
  // This ensures createdAt ordering matches the expected id ordering for orderby=id tests
  const rows = [...table.hashes()].sort((a, b) => {
    const numA = parseInt(a['id']?.replace(/\D/g, '') ?? '0') || 0;
    const numB = parseInt(b['id']?.replace(/\D/g, '') ?? '0') || 0;
    return numA - numB;
  });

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

    const status = statusMap[row['status']] ?? (row['status'] ? row['status'].toUpperCase() : 'DRAFT');
    const format = formatMap[row['format']] ?? (row['format'] ? row['format'].toUpperCase() : 'STANDARD');

    const post = await this.prisma.post.create({
      data: {
        authorId,
        title: row['title'] ?? 'Untitled',
        slug: row['slug'] ?? row['title']?.toLowerCase().replace(/\s+/g, '-') ?? 'untitled',
        content: row['content'] ?? null,
        excerpt: row['excerpt'] ?? null,
        status: status as any,
        format: format as any,
        sticky: row['sticky'] === 'true',
        commentStatus: (row['comment_status']?.toUpperCase() ?? 'OPEN') as any,
        pingStatus: (row['ping_status']?.toUpperCase() ?? 'OPEN') as any,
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
