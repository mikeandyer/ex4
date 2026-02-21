import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('系統中應不存在導覽選單 {string}', async function (this: CustomWorld, menuId: string) {
  const dbId = this.ids.get(menuId);
  if (!dbId) throw new Error(`找不到 '${menuId}' 的 ID`);

  const term = await this.prisma.term.findUnique({ where: { id: dbId } });
  assert.strictEqual(term, null, `導覽選單 '${menuId}' 應已被刪除，但仍存在於資料庫中`);
});
