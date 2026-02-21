import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('用戶 {string} 的 roles 應包含 {string}', async function (this: CustomWorld, userId: string, role: string) {
  const id = this.ids.get(userId) ?? userId;
  const user = await this.prisma.user.findUnique({ where: { id } });
  assert.ok(user, `找不到用戶 "${userId}"`);
  const roles = user.roles as string[];
  assert.ok(
    roles.some(r => r.toLowerCase() === role.toLowerCase()),
    `用戶 "${userId}" 的 roles 應包含 "${role}"，實際 ${JSON.stringify(roles)}`,
  );
});
