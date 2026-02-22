import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導覽選單 {string} 的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, menuId: string, metaKey: string, expectedValue: string) {
  const dbId = this.ids.get(menuId);
  if (!dbId) throw new Error(`找不到 '${menuId}' 的 ID`);

  const meta = await this.prisma.termMeta.findUnique({
    where: { termId_metaKey: { termId: dbId, metaKey } },
  });
  assert.ok(meta, `導覽選單 '${menuId}' 沒有 meta key '${metaKey}'`);

  assert.strictEqual(meta.metaValue, expectedValue, `導覽選單 '${menuId}' 的 meta '${metaKey}' 應為 '${expectedValue}'，實際為 '${meta.metaValue}'`);
});
