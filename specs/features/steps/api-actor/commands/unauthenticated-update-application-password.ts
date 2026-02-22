import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶更新用戶 {string} 的應用程式密碼 {string}，name 為 {string}', async function (this: CustomWorld, userId: string, uuid: string, name: string) {
  const dbId = this.ids.get(userId) ?? userId;

  const response = await fetch(`${this.baseUrl}/api/users/${dbId}/application-passwords/${uuid}`, {
    method: 'PUT',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ name }),
  });

  this.lastResponse = response;
});
