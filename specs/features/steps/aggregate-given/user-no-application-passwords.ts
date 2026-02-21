import { Given } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

Given('用戶 {string} 無應用程式密碼', async function (this: CustomWorld, userName: string) {
  const userId = this.ids.get(userName);
  if (!userId) throw new Error(`找不到用戶 '${userName}' 的 ID，請先建立用戶或認證`);

  await this.prisma.applicationPassword.deleteMany({
    where: { userId },
  });
});
