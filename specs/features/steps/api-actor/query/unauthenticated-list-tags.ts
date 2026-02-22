import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢標籤列表', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/tags`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
