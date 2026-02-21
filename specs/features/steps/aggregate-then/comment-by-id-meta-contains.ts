import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 留言 {string} 的 meta 應包含 {string} 為 {string}
 * @handler Aggregate-Then-Handler
 * @description 驗證指定留言（by alias）的 meta 資料包含指定鍵值
 */
Then('留言 {string} 的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, commentAlias: string, metaKey: string, metaValue: string) {
  const commentDbId = this.ids.get(commentAlias);
  if (!commentDbId) throw new Error(`找不到留言 '${commentAlias}' 的 ID`);

  const meta = await this.prisma.commentMeta.findFirst({
    where: { commentId: commentDbId, metaKey },
  });
  assert.ok(meta, `留言 '${commentAlias}' 的 meta 不包含 key '${metaKey}'`);
  assert.strictEqual(meta.metaValue, metaValue, `留言 '${commentAlias}' 的 meta '${metaKey}' 應為 '${metaValue}'，實際為 '${meta.metaValue}'`);
});
