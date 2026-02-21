import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Handler: Aggregate-Then-Handler — 驗證指定分類在 DB 中的 parent 為整數（0 = 無父分類）
Then(/^分類 "([^"]*)" 的 parent 應為 (\d+)$/, async function (this: CustomWorld, catId: string, expected: string) {
  const realId = this.ids.get(catId) ?? catId;
  const term = await this.prisma.term.findUnique({ where: { id: realId } });
  assert.ok(term, '分類不存在');

  const expectedInt = parseInt(expected, 10);
  if (expectedInt === 0) {
    assert.strictEqual(term.parentId, null, 'parent 應為 null（頂層分類）');
  } else {
    assert.ok(term.parentId !== null, 'parent 不應為 null');
  }
});
