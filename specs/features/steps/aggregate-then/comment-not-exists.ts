import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 系統中應不存在留言 {string}
 * @handler Aggregate-Then-Handler
 * @description 驗證指定留言已從資料庫永久刪除
 */
Then('系統中應不存在留言 {string}', async function (this: CustomWorld, commentAlias: string) {
  const commentDbId = this.ids.get(commentAlias);
  if (!commentDbId) throw new Error(`找不到留言 '${commentAlias}' 的 ID`);

  const comment = await this.prisma.comment.findUnique({ where: { id: commentDbId } });
  assert.strictEqual(comment, null, `留言 '${commentAlias}' 應已被永久刪除，但仍存在`);
});
