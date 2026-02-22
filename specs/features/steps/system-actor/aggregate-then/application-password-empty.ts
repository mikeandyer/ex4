import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * [事件風暴部位: Aggregate - ApplicationPassword]
 * 參考 Aggregate-Then-Handler.md
 */
Then(
  '用戶 {string} 的應用程式密碼應為空',
  async function (this: CustomWorld, userRef: string) {
    const userId = this.ids.get(userRef);
    if (!userId) throw new Error(`找不到用戶 '${userRef}' 的 ID`);

    const count = await this.prisma.applicationPassword.count({
      where: { userId },
    });
    assert.strictEqual(count, 0, `用戶 ${userRef} 的應用程式密碼應為空，實際 ${count} 筆`);
  },
);
