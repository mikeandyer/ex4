import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 留言的 meta 應包含 {string} 為 {string}
 * @handler Aggregate-Then-Handler
 * @description 驗證剛建立的留言的 meta 資料包含指定鍵值
 */
Then('留言的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, metaKey: string, metaValue: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const commentId = data.id as string;
  assert.ok(commentId, '回應中找不到留言 ID');

  const meta = await this.prisma.commentMeta.findFirst({
    where: { commentId, metaKey },
  });
  assert.ok(meta, `留言的 meta 不包含 key '${metaKey}'`);
  assert.strictEqual(meta.metaValue, metaValue, `留言的 meta '${metaKey}' 應為 '${metaValue}'，實際為 '${meta.metaValue}'`);
});
