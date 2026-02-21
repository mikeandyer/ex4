import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('系統中應不存在範本 {string}', async function (this: CustomWorld, templateId: string) {
  const realId = this.ids.get(templateId) ?? templateId;
  const count = await this.prisma.post.count({ where: { id: realId } });
  assert.strictEqual(count, 0, `範本 '${templateId}' 仍然存在`);
});
