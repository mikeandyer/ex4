import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * [事件風暴部位: Aggregate - ApplicationPassword]
 * 參考 Aggregate-Then-Handler.md
 * 支援 selector 格式：uuid、name:DisplayName
 */
function resolveSelector(selector: string): { byId?: string; byName?: string } {
  if (selector.startsWith('name:')) {
    return { byName: selector.slice(5) };
  }
  return { byId: selector };
}

Then(
  /^用戶 "([^"]*)" 的應用程式密碼 "([^"]*)" 的 ([\w_]+) 應為 ("[^"]*"|null)$/,
  async function (this: CustomWorld, userRef: string, selector: string, field: string, expected: string) {
    const expectedNorm = expected === 'null' ? 'null' : expected.replace(/^"|"$/g, '');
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

    if (expectedNorm === 'null') {
      const isNullish = value === null || value === undefined || value === '';
      assert.ok(isNullish, `欄位 ${field}：預期 null，實際 "${value}"`);
      return;
    }

    const valueStr = value instanceof Date ? value.toISOString() : String(value ?? '');
    const expectedResolved = this.ids.get(expectedNorm) ?? expectedNorm;

    if (value instanceof Date && /^\d{4}-\d{2}-\d{2}T[\d:.+-]+/.test(expectedResolved)) {
      const expectedDate = new Date(expectedResolved);
      assert.strictEqual(value.toISOString(), expectedDate.toISOString(), `欄位 ${field}：預期 "${expectedDate.toISOString()}"，實際 "${valueStr}"`);
      return;
    }
    assert.strictEqual(valueStr, expectedResolved, `欄位 ${field}：預期 "${expectedResolved}"，實際 "${valueStr}"`);
  },
);
