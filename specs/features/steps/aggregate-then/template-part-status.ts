import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('模板組件 {string} 的狀態應為 {string}', async function (this: CustomWorld, partId: string, expectedStatus: string) {
  const realId = this.ids.get(partId) ?? partId;
  const post = await this.prisma.post.findUnique({ where: { id: realId } });
  assert.ok(post, `找不到模板組件 '${partId}'`);
  assert.strictEqual(post.status.toLowerCase(), expectedStatus.toLowerCase(), `模板組件狀態不正確`);
});
