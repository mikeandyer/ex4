import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('系統中應不存在外掛 {string}', async function (this: CustomWorld, pluginId: string) {
  const plugin = await this.prisma.plugin.findUnique({ where: { id: pluginId } });
  assert.strictEqual(plugin, null, `外掛 '${pluginId}' 應不存在，但仍存在於資料庫中`);
});
