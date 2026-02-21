import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 留言的 parent 應為 {string}
 * @handler Aggregate-Then-Handler
 * @description 驗證剛建立的留言的 parent（parentId）欄位等於指定留言的 DB ID
 */
Then('留言的 parent 應為 {string}', async function (this: CustomWorld, parentAlias: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const commentId = data.id as string;
  assert.ok(commentId, '回應中找不到留言 ID');

  const comment = await this.prisma.comment.findUnique({ where: { id: commentId } });
  assert.ok(comment, '留言不存在');

  const expectedParentId = this.ids.get(parentAlias) ?? parentAlias;
  assert.strictEqual(comment.parentId ?? null, expectedParentId === '0' ? null : expectedParentId, `留言的 parent 應為 '${parentAlias}'`);
});
