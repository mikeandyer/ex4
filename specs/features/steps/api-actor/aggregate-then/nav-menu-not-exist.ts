import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導覽選單 {string} 應不存在', async function (this: CustomWorld, menuId: string) {
  const dbId = this.ids.get(menuId);
  if (!dbId) throw new Error(`找不到 '${menuId}' 的 ID`);

  const term = await this.prisma.term.findUnique({ where: { id: dbId } });
  assert.strictEqual(term, null, `導覽選單 '${menuId}' 應不存在，但仍存在於資料庫中`);
});
