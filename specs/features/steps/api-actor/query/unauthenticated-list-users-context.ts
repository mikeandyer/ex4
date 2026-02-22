import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢用戶列表，context 為 {string}', async function (this: CustomWorld, context: string) {
  const response = await fetch(`${this.baseUrl}/api/users?context=${encodeURIComponent(context)}`);
  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
