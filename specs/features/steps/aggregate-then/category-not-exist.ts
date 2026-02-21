import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Handler: Aggregate-Then-Handler — 驗證分類在資料庫中已不存在
Then('系統中應不存在分類 {string}', async function (this: CustomWorld, catId: string) {
  const realId = this.ids.get(catId) ?? catId;
  const term = await this.prisma.term.findUnique({ where: { id: realId } });
  assert.strictEqual(term, null, `分類 ${catId} 應已被刪除`);
});
