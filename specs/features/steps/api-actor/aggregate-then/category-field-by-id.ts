import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Handler: Aggregate-Then-Handler — 驗證指定分類在 DB 中的欄位值（字串）
// 匹配：分類 "CAT-01" 的 description 應為 "..."、分類 "CAT-01" 的 slug 應為 "..."
// 匹配：分類 "CAT-02" 的 parent 應為 "CAT-01"（需 ID 解析）
Then('分類 {string} 的 {word} 應為 {string}', async function (this: CustomWorld, catId: string, field: string, expected: string) {
  const realId = this.ids.get(catId) ?? catId;
  const term = await this.prisma.term.findUnique({ where: { id: realId } });
  assert.ok(term, '分類不存在');

  const dbField = field === 'parent' ? 'parentId' : field;
  const actual = (term as Record<string, unknown>)[dbField];

  const resolvedExpected = field === 'parent'
    ? (this.ids.get(expected) ?? expected)
    : expected;

  assert.strictEqual(String(actual ?? ''), resolvedExpected);
});
