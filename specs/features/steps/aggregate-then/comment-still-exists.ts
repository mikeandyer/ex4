import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 留言 {string} 仍然存在
 * @handler Aggregate-Then-Handler
 * @description 驗證指定留言仍存在於資料庫中（用於確認子留言未被連帶刪除）
 */
Then('留言 {string} 仍然存在', async function (this: CustomWorld, commentAlias: string) {
  const commentDbId = this.ids.get(commentAlias);
  if (!commentDbId) throw new Error(`找不到留言 '${commentAlias}' 的 ID`);

  const comment = await this.prisma.comment.findUnique({ where: { id: commentDbId } });
  assert.ok(comment, `留言 '${commentAlias}' 應仍存在，但已被刪除`);
});
