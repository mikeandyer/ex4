import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有 {int} 筆已發布媒體', async function (this: CustomWorld, count: number) {
  let authorId = this.ids.values().next().value as string | undefined;
  if (!authorId) {
    const systemUser = await this.prisma.user.upsert({
      where: { username: 'system' },
      update: {},
      create: {
        username: 'system',
        email: 'system@test.com',
        slug: 'system',
        displayName: 'System',
        passwordHash: 'hashed_password_placeholder',
        roles: ['AUTHOR'],
      },
    });
    authorId = systemUser.id;
  }

  const baseDate = new Date();
  for (let i = 0; i < count; i++) {
    const mediaDate = new Date(baseDate.getTime() + i * 86400000);
    await this.prisma.post.create({
      data: {
        authorId,
        title: `Media ${i + 1}`,
        slug: `media-bulk-${i + 1}-${Date.now()}`,
        status: 'INHERIT' as any,
        type: 'ATTACHMENT' as any,
        mimeType: 'image/jpeg',
        publishedAt: mediaDate,
        createdAt: mediaDate,
        updatedAt: mediaDate,
      },
    });
  }
});
