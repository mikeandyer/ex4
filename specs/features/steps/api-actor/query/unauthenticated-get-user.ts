import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢用戶 {string}', async function (this: CustomWorld, userId: string) {
  const id = userId === 'me' ? 'me' : (this.ids.get(userId) ?? userId);
  const response = await fetch(`${this.baseUrl}/api/users/${id}`);
  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
