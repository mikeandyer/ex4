import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 留言 {string} 的 content raw 應為 {string}
 * @step 留言 {string} 的 status 應為 {string}
 * @step 留言 {string} 的 author_name 應為 {string}
 * @step 留言 {string} 的 author_email 應為 {string}
 * @step 留言 {string} 的 author_url 應為 {string}
 * @step 留言 {string} 的 date 應為 {string}
 * @handler Aggregate-Then-Handler
 * @description 驗證指定留言（by alias）的某欄位值（通用步驟）
 *              使用 regex 匹配所有「留言 "X" 的 Y 應為 "Z"」格式
 */
Then(/^留言 "([^"]*)" 的 (.+) 應為 "([^"]*)"$/, async function (this: CustomWorld, commentAlias: string, field: string, expected: string) {
  const commentDbId = this.ids.get(commentAlias);
  if (!commentDbId) throw new Error(`找不到留言 '${commentAlias}' 的 ID`);

  const comment = await this.prisma.comment.findUnique({ where: { id: commentDbId } });
  assert.ok(comment, `留言 '${commentAlias}' 不存在`);

  const fieldMap: Record<string, (c: any) => string> = {
    'content raw': (c) => c.content,
    'status': (c) => c.status?.toLowerCase(),
    'author_name': (c) => c.authorName,
    'author_email': (c) => c.authorEmail,
    'author_url': (c) => c.authorUrl,
    'date': (c) => c.createdAt?.toISOString()?.replace('Z', '').substring(0, 19),
  };

  const getter = fieldMap[field];
  assert.ok(getter, `不支援的欄位: ${field}`);
  const actual = getter(comment);
  assert.strictEqual(actual, expected, `留言 '${commentAlias}' 的 ${field} 應為 '${expected}'，實際為 '${actual}'`);
});
