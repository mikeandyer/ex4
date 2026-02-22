import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('模板組件 {string} 有 {int} 筆修訂版本', async function (this: CustomWorld, templatePartId: string, count: number) {
  const parentId = this.ids.get(templatePartId);
  if (!parentId) throw new Error(`找不到模板組件 '${templatePartId}' 的真實 ID`);
  const defaultAuthor = await this.prisma.user.upsert({
    where: { username: '__default_author__' },
    update: {},
    create: { username: '__default_author__', email: 'default@test.com', slug: 'default-author', displayName: 'Default Author', passwordHash: 'hash', roles: ['ADMINISTRATOR'] },
  });
  for (let i = 1; i <= count; i++) {
    await this.prisma.post.create({
      data: {
        authorId: defaultAuthor.id,
        title: `Revision ${i} of ${templatePartId}`,
        slug: `${templatePartId}-revision-${i}-${Date.now()}-${i}`,
        status: 'INHERIT' as any,
        type: 'REVISION' as any,
        parentId: parentId,
      },
    });
  }
});
