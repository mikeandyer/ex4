import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('選單項目 {string} 有以下修訂版本：', async function (this: CustomWorld, itemId: string, table: DataTable) {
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

  const rows = table.hashes();

  for (const row of rows) {
    const createdAt = row['date'] ? new Date(row['date']) : new Date();

    const revision = await this.prisma.post.create({
      data: {
        authorId,
        title: row['title'] ?? 'Menu Item',
        slug: `${parentDbId}-revision-v${row['id'] ?? Date.now()}`,
        status: 'INHERIT',
        type: 'REVISION',
        parentId: parentDbId,
        createdAt,
        updatedAt: createdAt,
      },
    });

    if (row['url']) {
      await this.prisma.postMeta.create({
        data: { postId: revision.id, metaKey: '_menu_item_url', metaValue: row['url'] },
      });
    }

    if (row['id']) this.ids.set(row['id'], revision.id);
  }
});
