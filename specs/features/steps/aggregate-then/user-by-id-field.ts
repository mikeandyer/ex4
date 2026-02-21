import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('用戶 {string} 的 {word} 應為 {string}', async function (this: CustomWorld, userId: string, field: string, expected: string) {
  const id = this.ids.get(userId) ?? userId;
  const user = await this.prisma.user.findUnique({ where: { id } });
  assert.ok(user, `找不到用戶 "${userId}"`);
  assert.strictEqual(String((user as Record<string, unknown>)[field]), expected, `用戶 "${userId}" 的 ${field} 應為 "${expected}"`);
});
