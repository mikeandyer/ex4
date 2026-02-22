import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有 {int} 篇已發布文章', async function (this: CustomWorld, count: number) {
  let authorId = this.ids.values().next().value;
  if (!authorId) {
    const user = await this.prisma.user.upsert({
      where: { username: 'BulkAuthor' },
      update: {},
      create: {
        username: 'BulkAuthor',
        email: 'bulkauthor@test.com',
        slug: 'bulkauthor',
        displayName: 'BulkAuthor',
        passwordHash: 'hashed_password_placeholder',
        roles: ['AUTHOR'],
      },
    });
    authorId = user.id;
    this.ids.set('BulkAuthor', user.id);
  }

  const baseDate = new Date('2025-01-01T00:00:00Z');

  for (let i = 0; i < count; i++) {
    const publishedAt = new Date(baseDate.getTime() + i * 86400000); // 每篇間隔一天
    await this.prisma.post.create({
      data: {
        authorId,
        title: `Bulk Post ${i + 1}`,
        slug: `bulk-post-${i + 1}`,
        status: 'PUBLISH',
        publishedAt,
        createdAt: publishedAt,
      },
    });
  }
});
