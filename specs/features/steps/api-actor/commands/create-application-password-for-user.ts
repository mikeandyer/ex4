import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 為用戶 {string} 建立應用程式密碼，name 為 {string}', async function (this: CustomWorld, userName: string, targetUserId: string, name: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(targetUserId) ?? targetUserId;

  const response = await fetch(`${this.baseUrl}/api/users/${dbId}/application-passwords`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ name }),
  });

  this.lastResponse = response;
});
