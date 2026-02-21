import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢用戶 {string} 的應用程式密碼列表', async function (this: CustomWorld, userId: string) {
  const dbId = this.ids.get(userId) ?? userId;

  const response = await fetch(`${this.baseUrl}/api/users/${dbId}/application-passwords`);

  this.lastResponse = response;
});
