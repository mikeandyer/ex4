import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('系統中應不存在標籤 {string}', async function (this: CustomWorld, tagId: string) {
  const realId = this.ids.get(tagId) ?? tagId;
  const count = await this.prisma.term.count({ where: { id: realId } });
  assert.strictEqual(count, 0, `標籤 '${tagId}' 仍然存在`);
});
