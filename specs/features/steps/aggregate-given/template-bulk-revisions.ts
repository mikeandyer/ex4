import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('範本 {string} 有 {int} 筆修訂版本', async function (this: CustomWorld, templateId: string, count: number) {
  const parentId = this.ids.get(templateId);
  if (!parentId) throw new Error(`找不到範本 '${templateId}' 的真實 ID`);
  const defaultAuthor = await this.prisma.user.findFirst();
  if (!defaultAuthor) throw new Error('找不到任何用戶');
  for (let i = 1; i <= count; i++) {
    await this.prisma.post.create({
      data: {
        authorId: defaultAuthor.id,
        title: `Revision ${i} of ${templateId}`,
        slug: `${templateId}-revision-${i}-${Date.now()}-${i}`,
        status: 'INHERIT' as any,
        type: 'REVISION' as any,
        parentId: parentId,
      },
    });
  }
});
