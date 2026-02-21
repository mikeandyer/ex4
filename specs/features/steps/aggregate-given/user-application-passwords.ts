import { Given, DataTable } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 有以下應用程式密碼：', async function (this: CustomWorld, userRef: string, dataTable: DataTable) {
  // userRef can be a user name (e.g. "Alice") or a user ID (e.g. "USER-01")
  const userId = this.ids.get(userRef);
  if (!userId) throw new Error(`找不到用戶 '${userRef}' 的 ID，請先建立用戶或認證`);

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
