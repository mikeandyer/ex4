import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢用戶列表，篩選角色為 {string}', async function (this: CustomWorld, role: string) {
  const response = await fetch(`${this.baseUrl}/api/users?roles=${encodeURIComponent(role)}`);
  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
