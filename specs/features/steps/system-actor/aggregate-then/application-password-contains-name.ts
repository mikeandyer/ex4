import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * [事件風暴部位: Aggregate - ApplicationPassword]
 * 參考 Aggregate-Then-Handler.md
 */
Then(
  '用戶 {string} 的應用程式密碼應包含 name 為 {string} 的記錄',
  async function (this: CustomWorld, userRef: string, expectedName: string) {
    const userId = this.ids.get(userRef);
    if (!userId) throw new Error(`找不到用戶 '${userRef}' 的 ID`);

    const found = await this.prisma.applicationPassword.findFirst({
      where: { userId, name: expectedName },
    });
    assert.ok(found, `用戶 ${userRef} 的應用程式密碼中應包含 name 為 "${expectedName}" 的記錄`);
  },
);
