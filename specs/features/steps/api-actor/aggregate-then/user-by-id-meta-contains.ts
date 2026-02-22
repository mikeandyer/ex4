import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('用戶 {string} 的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, userId: string, key: string, expected: string) {
  const id = this.ids.get(userId) ?? userId;
  const meta = await this.prisma.userMeta.findFirst({ where: { userId: id, metaKey: key } });
  assert.ok(meta, `找不到用戶 "${userId}" 的 meta key "${key}"`);
  assert.strictEqual(meta.metaValue, expected, `用戶 "${userId}" 的 meta["${key}"] 應為 "${expected}"`);
});
