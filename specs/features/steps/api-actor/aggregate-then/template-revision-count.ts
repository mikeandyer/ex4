import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('範本 {string} 的修訂版本數量應為 {int}', async function (this: CustomWorld, templateId: string, expectedCount: number) {
  const parentId = this.ids.get(templateId) ?? templateId;
  const count = await this.prisma.post.count({
    where: { parentId, type: 'REVISION' as any },
  });
  assert.strictEqual(count, expectedCount, `修訂版本數量不正確：預期 ${expectedCount}，實際 ${count}`);
});
