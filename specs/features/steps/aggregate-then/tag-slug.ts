import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('標籤 {string} 的 slug 應為 {string}', async function (this: CustomWorld, tagId: string, expectedSlug: string) {
  const realId = this.ids.get(tagId) ?? tagId;
  const term = await this.prisma.term.findUnique({ where: { id: realId } });
  assert.ok(term, `找不到標籤 '${tagId}'`);
  assert.strictEqual(term.slug, expectedSlug, `標籤 slug 不正確：預期 '${expectedSlug}'，實際 '${term.slug}'`);
});
