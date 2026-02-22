import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導覽選單 {string} 的 slug 不應為空', async function (this: CustomWorld, menuId: string) {
  const dbId = this.ids.get(menuId);
  if (!dbId) throw new Error(`找不到 '${menuId}' 的 ID`);

  const term = await this.prisma.term.findUnique({ where: { id: dbId } });
  assert.ok(term, `導覽選單 '${menuId}' 不存在`);

  assert.ok(term.slug != null && term.slug !== '', `導覽選單 '${menuId}' 的 slug 不應為空`);
});
