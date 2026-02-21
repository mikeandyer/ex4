import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 更新用戶 {string} 的應用程式密碼 {string}，name 為 {string}', async function (this: CustomWorld, userName: string, targetUserId: string, uuid: string, name: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const dbId = this.ids.get(targetUserId) ?? targetUserId;

  const response = await fetch(`${this.baseUrl}/api/users/${dbId}/application-passwords/${uuid}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ name }),
  });

  this.lastResponse = response;
});
