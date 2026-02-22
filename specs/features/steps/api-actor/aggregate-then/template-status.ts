import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('範本 {string} 的狀態應為 {string}', async function (this: CustomWorld, templateId: string, expectedStatus: string) {
  const realId = this.ids.get(templateId) ?? templateId;
  const post = await this.prisma.post.findUnique({ where: { id: realId } });
  assert.ok(post, `找不到範本 '${templateId}'`);
  assert.strictEqual(post.status.toLowerCase(), expectedStatus.toLowerCase(), `範本狀態不正確`);
});
