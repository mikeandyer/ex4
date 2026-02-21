import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('系統中應不存在導航 {string}', async function (this: CustomWorld, navId: string) {
  const dbId = this.ids.get(navId);
  if (!dbId) throw new Error(`找不到 '${navId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.strictEqual(post, null, `導航 '${navId}' 應已被刪除，但仍存在於資料庫中`);
});
