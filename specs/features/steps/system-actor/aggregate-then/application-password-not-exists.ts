import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * [事件風暴部位: Aggregate - ApplicationPassword]
 * 參考 Aggregate-Then-Handler.md
 */
Then(
  '用戶 {string} 的應用程式密碼 {string} 應不存在',
  async function (this: CustomWorld, userRef: string, uuid: string) {
    const userId = this.ids.get(userRef);
    if (!userId) throw new Error(`找不到用戶 '${userRef}' 的 ID`);

    const found = await this.prisma.applicationPassword.findFirst({
      where: { userId, id: uuid },
    });
    assert.strictEqual(found, null, `用戶 ${userRef} 的應用程式密碼 "${uuid}" 應不存在`);
  },
);
