import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('外掛 {string} 的 {word} 應為 {string}', async function (this: CustomWorld, pluginId: string, field: string, expected: string) {
  const plugin = await this.prisma.plugin.findUnique({ where: { id: pluginId } });
  assert.ok(plugin, `外掛 '${pluginId}' 不存在於資料庫中`);

  const actual = (plugin as Record<string, unknown>)[field];
  assert.strictEqual(String(actual), expected, `外掛 '${pluginId}' 的 ${field} 預期 "${expected}"，實際 "${actual}"`);
});
