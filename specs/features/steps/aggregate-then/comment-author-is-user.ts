import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 留言的 author 應為用戶 {string} 的 ID
 * @handler Aggregate-Then-Handler
 * @description 驗證剛建立的留言的 author（authorId）欄位等於指定用戶的 DB ID
 */
Then('留言的 author 應為用戶 {string} 的 ID', async function (this: CustomWorld, userName: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const commentId = data.id as string;
  assert.ok(commentId, '回應中找不到留言 ID');

  const comment = await this.prisma.comment.findUnique({ where: { id: commentId } });
  assert.ok(comment, '留言不存在');

  const expectedUserId = this.ids.get(userName);
  assert.ok(expectedUserId, `找不到用戶 '${userName}' 的 ID`);
  assert.strictEqual(comment.authorId, expectedUserId, `留言的 author 應為用戶 '${userName}' 的 ID`);
});
