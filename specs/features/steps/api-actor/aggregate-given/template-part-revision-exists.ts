import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('模板組件 {string} 有以下修訂版本：', async function (this: CustomWorld, templatePartId: string, table: DataTable) {
  const parentId = this.ids.get(templatePartId);
  if (!parentId) throw new Error(`找不到模板組件 '${templatePartId}' 的真實 ID`);
  const defaultAuthor = await this.prisma.user.upsert({
    where: { username: '__default_author__' },
    update: {},
    create: { username: '__default_author__', email: 'default@test.com', slug: 'default-author', displayName: 'Default Author', passwordHash: 'hash', roles: ['ADMINISTRATOR'] },
  });
  for (const row of table.hashes()) {
    const revision = await this.prisma.post.create({
      data: {
        authorId: defaultAuthor.id,
        title: row['title'] ?? `Revision of ${templatePartId}`,
        slug: `${templatePartId}-revision-${row['id']}`,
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
