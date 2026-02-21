import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶為用戶 {string} 建立應用程式密碼，name 為 {string}', async function (this: CustomWorld, userId: string, name: string) {
  const dbId = this.ids.get(userId) ?? userId;

  const response = await fetch(`${this.baseUrl}/api/users/${dbId}/application-passwords`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ name }),
  });

  this.lastResponse = response;
});
