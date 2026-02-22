import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('標籤 {string} 的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, tagId: string, metaKey: string, expectedValue: string) {
  const realId = this.ids.get(tagId) ?? tagId;
  const termMeta = await this.prisma.termMeta.findUnique({
    where: { termId_metaKey: { termId: realId, metaKey } },
  });
  assert.ok(termMeta, `找不到標籤 '${tagId}' 的 meta '${metaKey}'`);
  assert.strictEqual(termMeta.metaValue, expectedValue, `meta 值不正確`);
});
