import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('系統中應不存在修訂版本 {string}', async function (this: CustomWorld, revisionId: string) {
  const realId = this.ids.get(revisionId) ?? revisionId;
  const count = await this.prisma.post.count({ where: { id: realId } });
  assert.strictEqual(count, 0, `修訂版本 '${revisionId}' 仍然存在`);
});
