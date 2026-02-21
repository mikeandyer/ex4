import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('系統中應不存在用戶 {string}', async function (this: CustomWorld, userId: string) {
  const id = this.ids.get(userId) ?? userId;
  const user = await this.prisma.user.findUnique({ where: { id } });
  assert.strictEqual(user, null, `用戶 "${userId}" 不應存在於資料庫中`);
});
