import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('標籤 {string} 的名稱應為 {string}', async function (this: CustomWorld, tagId: string, expectedName: string) {
  const realId = this.ids.get(tagId) ?? tagId;
  const term = await this.prisma.term.findUnique({ where: { id: realId } });
  assert.ok(term, `找不到標籤 '${tagId}'`);
  assert.strictEqual(term.name, expectedName, `標籤名稱不正確：預期 '${expectedName}'，實際 '${term.name}'`);
});
