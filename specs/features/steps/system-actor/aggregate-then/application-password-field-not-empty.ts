import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * [事件風暴部位: Aggregate - ApplicationPassword]
 * 參考 Aggregate-Then-Handler.md
 */
function resolveSelector(selector: string): { byId?: string; byName?: string } {
  if (selector.startsWith('name:')) {
    return { byName: selector.slice(5) };
  }
  return { byId: selector };
}

Then(
  '用戶 {string} 的應用程式密碼 {string} 的 {word} 應不為空',
  async function (this: CustomWorld, userRef: string, selector: string, field: string) {
    const userId = this.ids.get(userRef);
    if (!userId) throw new Error(`找不到用戶 '${userRef}' 的 ID`);

    const { byId, byName } = resolveSelector(selector);
    const where: { userId: string; id?: string; name?: string } = { userId };
    if (byId) where.id = byId;
    if (byName) where.name = byName;

    const row = await this.prisma.applicationPassword.findFirst({ where });
    assert.ok(row, `找不到應用程式密碼：${selector}`);

    const dbFieldMap: Record<string, string> = {
      uuid: 'id',
      name: 'name',
      app_id: 'appId',
      created: 'createdAt',
      last_used: 'lastUsed',
      last_ip: 'lastIp',
    };
    const dbField = dbFieldMap[field] ?? field;
    const value = (row as Record<string, unknown>)[dbField];
    assert.ok(value != null && value !== '', `欄位 ${field} 應不為空`);
  },
);
