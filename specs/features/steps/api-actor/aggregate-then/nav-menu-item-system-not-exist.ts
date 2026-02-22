import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('系統中應不存在選單項目 {string}', async function (this: CustomWorld, itemId: string) {
  const dbId = this.ids.get(itemId);
  if (!dbId) throw new Error(`找不到 '${itemId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.strictEqual(post, null, `選單項目 '${itemId}' 應已被刪除，但仍存在於資料庫中`);
});
