import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢用戶 {string}，context 為 {string}', async function (this: CustomWorld, userId: string, context: string) {
  const id = this.ids.get(userId) ?? userId;
  const response = await fetch(`${this.baseUrl}/api/users/${id}?context=${encodeURIComponent(context)}`);
  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
