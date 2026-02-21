import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('導覽選單 {string} 有 {int} 個選單項目', async function (this: CustomWorld, menuId: string, count: number) {
  const dbTermId = this.ids.get(menuId);
  if (!dbTermId) throw new Error(`找不到導覽選單 '${menuId}' 的 ID`);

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
    const item = await this.prisma.post.create({
      data: {
        authorId,
        title: `Menu Item ${i}`,
        slug: `menu-item-${i}-${Date.now()}`,
        status: 'PUBLISH',
        type: 'NAV_MENU_ITEM',
        menuOrder: i,
      },
    });

    await this.prisma.postMeta.create({
      data: { postId: item.id, metaKey: '_menu_item_url', metaValue: `https://example.com/item-${i}` },
    });
    await this.prisma.postMeta.create({
      data: { postId: item.id, metaKey: '_menu_item_type', metaValue: 'custom' },
    });

    await this.prisma.termRelationship.create({
      data: { postId: item.id, termId: dbTermId },
    });
  }
});
