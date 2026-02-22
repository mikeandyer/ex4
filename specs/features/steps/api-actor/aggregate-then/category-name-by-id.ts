import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Handler: Aggregate-Then-Handler — 驗證指定分類在 DB 中的名稱
Then('分類 {string} 的名稱應為 {string}', async function (this: CustomWorld, catId: string, expectedName: string) {
  const realId = this.ids.get(catId) ?? catId;
  const term = await this.prisma.term.findUnique({ where: { id: realId } });
  assert.ok(term, '分類不存在');
  assert.strictEqual(term.name, expectedName);
});
