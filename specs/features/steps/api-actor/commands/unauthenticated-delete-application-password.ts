import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶刪除用戶 {string} 的應用程式密碼 {string}', async function (this: CustomWorld, userId: string, uuid: string) {
  const dbId = this.ids.get(userId) ?? userId;

  const response = await fetch(`${this.baseUrl}/api/users/${dbId}/application-passwords/${uuid}`, {
    method: 'DELETE',
  });

  this.lastResponse = response;
});
