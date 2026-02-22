import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導航 {string} 的修訂版本 {string} 應不存在', async function (this: CustomWorld, navId: string, revisionId: string) {
  const revisionDbId = this.ids.get(revisionId);
  if (!revisionDbId) throw new Error(`找不到修訂版本 '${revisionId}' 的 ID`);

  const revision = await this.prisma.post.findUnique({ where: { id: revisionDbId } });
  assert.strictEqual(revision, null, `導航 '${navId}' 的修訂版本 '${revisionId}' 應不存在，但仍存在於資料庫中`);
});
