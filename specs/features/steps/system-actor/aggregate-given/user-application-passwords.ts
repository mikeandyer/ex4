import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

/**
 * [事件風暴部位: Aggregate - ApplicationPassword]
 * 參考 Aggregate-Given-Handler.md
 */
Given('用戶 {string} 有以下應用程式密碼：', async function (this: CustomWorld, userRef: string, dataTable: DataTable) {
  const userId = this.ids.get(userRef);
  if (!userId) throw new Error(`找不到用戶 '${userRef}' 的 ID，請先建立用戶`);

  const rows = dataTable.hashes();

  for (const row of rows) {
    await this.prisma.applicationPassword.create({
      data: {
        id: row['uuid'],
        userId,
        name: row['name'],
        appId: row['app_id'] ?? null,
        passwordHash: 'fake_hashed_password_placeholder',
        lastUsed: row['last_used'] ? new Date(row['last_used']) : null,
        lastIp: row['last_ip'] ?? null,
        createdAt: row['created'] ? new Date(row['created']) : new Date(),
      },
    });
  }
});
