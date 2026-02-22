import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('導覽選單 {string} 包含以下選單項目：', async function (this: CustomWorld, menuId: string, table: DataTable) {
  const dbTermId = this.ids.get(menuId);
  if (!dbTermId) throw new Error(`找不到導覽選單 '${menuId}' 的 ID`);

  const statusMap: Record<string, string> = {
    'publish': 'PUBLISH', 'draft': 'DRAFT', 'PUBLISH': 'PUBLISH', 'DRAFT': 'DRAFT',
  };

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
    const status = statusMap[row['status']] ?? 'PUBLISH';
    const menuOrder = row['menu_order'] ? parseInt(row['menu_order']) : 1;

    const item = await this.prisma.post.create({
      data: {
        authorId,
        title: row['title'] ?? 'Menu Item',
        slug: (row['title'] ?? `item-${Date.now()}`).toLowerCase().replace(/\s+/g, '-'),
        status: status as any,
        type: 'NAV_MENU_ITEM',
        menuOrder,
        parentId: row['parent'] ? (this.ids.get(row['parent']) ?? null) : null,
      },
    });

    const metaEntries: Array<{ key: string; value: string }> = [];
    if (row['url']) metaEntries.push({ key: '_menu_item_url', value: row['url'] });
    if (row['type']) metaEntries.push({ key: '_menu_item_type', value: row['type'] });
    if (row['object']) metaEntries.push({ key: '_menu_item_object', value: row['object'] });
    if (row['object_id']) metaEntries.push({ key: '_menu_item_object_id', value: row['object_id'] });
    if (row['target']) metaEntries.push({ key: '_menu_item_target', value: row['target'] });
    if (row['attr_title']) metaEntries.push({ key: '_menu_item_attr_title', value: row['attr_title'] });

    for (const entry of metaEntries) {
      await this.prisma.postMeta.create({
        data: { postId: item.id, metaKey: entry.key, metaValue: entry.value },
      });
    }

    await this.prisma.termRelationship.create({
      data: { postId: item.id, termId: dbTermId },
    });

    if (row['id']) this.ids.set(row['id'], item.id);
    if (row['title']) this.ids.set(row['title'], item.id);
  }
});
