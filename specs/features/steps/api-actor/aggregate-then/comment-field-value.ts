import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 留言的 {word} 應為 {string}
 * @handler Aggregate-Then-Handler
 * @description 驗證剛建立的留言（從 lastResponse 取得 ID）的指定欄位值
 *              適用於 create-comment 後驗證 author_name, status, type, author_url 等
 */
Then('留言的 {word} 應為 {string}', async function (this: CustomWorld, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const commentId = data.id as string;
  assert.ok(commentId, '回應中找不到留言 ID');

  const comment = await this.prisma.comment.findUnique({ where: { id: commentId } });
  assert.ok(comment, `留言不存在`);

  const fieldMap: Record<string, string> = {
    author_name: 'authorName',
    author_email: 'authorEmail',
    author_url: 'authorUrl',
    status: 'status',
    type: 'type',
    parent: 'parentId',
  };

  // Resolve symbolic IDs only for ID reference fields (e.g., parent: CMT-001 → actual UUID)
  const idReferenceFields = new Set(['parent']);
  const resolvedExpected = idReferenceFields.has(field) ? (this.ids.get(expected) ?? expected) : expected;

  const dbField = fieldMap[field] ?? field;
  const actual = (comment as any)[dbField];
  const actualStr = typeof actual === 'string' ? actual.toLowerCase() : String(actual ?? '');
  const expectedStr = resolvedExpected.toLowerCase();
  assert.strictEqual(actualStr, expectedStr, `留言的 ${field} 應為 '${expected}'，實際為 '${actual}'`);
});
