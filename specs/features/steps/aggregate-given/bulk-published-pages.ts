import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有 {int} 個已發布頁面', async function (this: CustomWorld, count: number) {
  let authorId = this.ids.values().next().value as string | undefined;
  if (!authorId) {
    const user = await this.prisma.user.upsert({
      where: { username: 'BulkPageAuthor' },
      update: {},
      create: {
        username: 'BulkPageAuthor',
        email: 'bulkpageauthor@test.com',
        slug: 'bulkpageauthor',
        displayName: 'BulkPageAuthor',
        passwordHash: 'hashed_password_placeholder',
        roles: ['AUTHOR'],
      },
    });
    authorId = user.id;
    this.ids.set('BulkPageAuthor', user.id);
  }

  const baseDate = new Date('2025-01-01T00:00:00Z');

  for (let i = 0; i < count; i++) {
    const publishedAt = new Date(baseDate.getTime() + i * 86400000);
    await this.prisma.post.create({
      data: {
        authorId,
        title: `Bulk Page ${i + 1}`,
        slug: `bulk-page-${i + 1}`,
        status: 'PUBLISH',
        type: 'PAGE',
        publishedAt,
        createdAt: publishedAt,
      },
    });
  }
});
