import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('模板組件 {string} 應仍然存在', async function (this: CustomWorld, partId: string) {
  const realId = this.ids.get(partId) ?? partId;
  const count = await this.prisma.post.count({ where: { id: realId } });
  assert.ok(count > 0, `模板組件 '${partId}' 不存在`);
});
