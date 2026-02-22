import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('範本 {string} 有以下修訂版本：', async function (this: CustomWorld, templateId: string, table: DataTable) {
  const parentId = this.ids.get(templateId);
  if (!parentId) throw new Error(`找不到範本 '${templateId}' 的真實 ID`);
  const defaultAuthor = await this.prisma.user.upsert({
    where: { username: '__default_author__' },
    update: {},
    create: { username: '__default_author__', email: 'default@test.com', slug: 'default-author', displayName: 'Default Author', passwordHash: 'hash', roles: ['ADMINISTRATOR'] },
  });
  for (const row of table.hashes()) {
    const revision = await this.prisma.post.create({
      data: {
        authorId: defaultAuthor.id,
        title: row['title'] ?? `Revision of ${templateId}`,
        slug: `${templateId}-revision-${row['id']}`,
        status: 'INHERIT' as any,
        type: 'REVISION' as any,
        parentId: parentId,
        content: row['content'] ?? '',
        createdAt: row['date'] ? new Date(row['date']) : undefined,
      },
    });
    this.ids.set(row['id'], revision.id);
  }
});
