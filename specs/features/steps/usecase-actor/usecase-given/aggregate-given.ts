// UseCase-Given: DB 前置資料設定
// 參照 System-Actor Aggregate-Given-Handler 模式

import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 無任何應用程式密碼', async function (this: CustomWorld, userId: string) {
  // 確保指定用戶在 DB 中沒有任何應用程式密碼
  await this.prisma.applicationPassword.deleteMany({
    where: { userId },
  });
});
