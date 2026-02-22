import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('選單項目 {string} 有 {int} 筆修訂版本', async function (this: CustomWorld, itemId: string, count: number) {
  const parentDbId = this.ids.get(itemId);
  if (!parentDbId) throw new Error(`找不到選單項目 '${itemId}' 的 ID`);

  let authorId = this.ids.get('system_author');
  if (!authorId) {
    const user = await this.prisma.user.upsert({
      where: { username: 'system_author' },
      update: {},
      create: {
        username: 'system_author',
        email: 'system_author@test.com',
        slug: 'system-author',
        displayName: 'System Author',
        passwordHash: 'hashed_password_placeholder',
        roles: ['ADMINISTRATOR'],
      },
    });
    authorId = user.id;
    this.ids.set('system_author', user.id);
  }

  for (let i = 1; i <= count; i++) {
    await this.prisma.post.create({
      data: {
        authorId,
        title: `Menu Item Revision ${i}`,
        slug: `${parentDbId}-revision-v${i}`,
        status: 'INHERIT',
        type: 'REVISION',
        parentId: parentDbId,
      },
    });
  }
});
