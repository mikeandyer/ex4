import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('系統中應不存在模板組件 {string}', async function (this: CustomWorld, partId: string) {
  const realId = this.ids.get(partId) ?? partId;
  const count = await this.prisma.post.count({ where: { id: realId } });
  assert.strictEqual(count, 0, `模板組件 '${partId}' 仍然存在`);
});
