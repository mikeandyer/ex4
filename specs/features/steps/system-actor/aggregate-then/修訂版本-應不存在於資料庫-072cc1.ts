import assert from 'node:assert';
import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import { revisionRefToUuid } from '../helpers/post-given-helper';

Then('修訂版本 {string} 應不存在於資料庫', async function (this: CustomWorld, param1: string) {
  const revId = this.ids.get(param1) ?? revisionRefToUuid(param1);
  const post = await this.prisma.post.findFirst({ where: { id: revId, type: 'REVISION' } });
  assert.strictEqual(post, null, `修訂版本 ${param1} 應不存在於資料庫，但找到了`);
});
