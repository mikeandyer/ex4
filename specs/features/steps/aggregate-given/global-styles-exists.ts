import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('系統中有全域樣式，ID 為 {string}', async function (this: CustomWorld, gsId: string) {
  let authorId = this.ids.values().next().value as string | undefined;
  if (!authorId) {
    const sysUser = await this.prisma.user.upsert({
      where: { username: 'system' },
      update: {},
      create: { username: 'system', email: 'system@example.com', slug: 'system', passwordHash: 'x', roles: ['ADMINISTRATOR'] },
    });
    authorId = sysUser.id;
  }

  const post = await this.prisma.post.create({
    data: {
      authorId,
      title: `Global Styles ${gsId}`,
      slug: `global-styles-${gsId}`,
      status: 'PUBLISH' as any,
      type: 'WP_GLOBAL_STYLES' as any,
    },
  });

  this.ids.set(gsId, post.id);
});
