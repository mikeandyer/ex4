import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導覽選單 {string} 的 auto_add 應為 {word}', async function (this: CustomWorld, menuId: string, expectedAutoAdd: string) {
  const dbId = this.ids.get(menuId);
  if (!dbId) throw new Error(`找不到 '${menuId}' 的 ID`);

  const meta = await this.prisma.termMeta.findUnique({
    where: { termId_metaKey: { termId: dbId, metaKey: 'auto_add' } },
  });
  assert.ok(meta, `導覽選單 '${menuId}' 沒有 auto_add meta`);

  assert.strictEqual(meta.metaValue, expectedAutoAdd, `導覽選單 '${menuId}' 的 auto_add 應為 '${expectedAutoAdd}'，實際為 '${meta.metaValue}'`);
});
