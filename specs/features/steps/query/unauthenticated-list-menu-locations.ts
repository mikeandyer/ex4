import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢選單位置列表', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/menu-locations`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
