import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('標籤 {string} 的 description 應為 {string}', async function (this: CustomWorld, tagId: string, expectedDescription: string) {
  const realId = this.ids.get(tagId) ?? tagId;
  const term = await this.prisma.term.findUnique({ where: { id: realId } });
  assert.ok(term, `找不到標籤 '${tagId}'`);
  assert.strictEqual(term.description, expectedDescription, `標籤描述不正確`);
});
