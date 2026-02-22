import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('頁面的 type 應為 {string}', async function (this: CustomWorld, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const id = data.id as string;
  assert.ok(id, '查詢結果沒有 id 欄位');

  const page = await this.prisma.post.findUnique({ where: { id } });
  assert.ok(page, `頁面 '${id}' 不存在`);

  const actual = (page.type ?? '').toLowerCase();
  const expectedLower = expected.toLowerCase();
  assert.strictEqual(actual, expectedLower, `type 應為 '${expectedLower}'，實際為 '${actual}'`);
});
