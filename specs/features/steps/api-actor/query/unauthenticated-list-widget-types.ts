import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢小工具類型列表', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/widget-types`);
  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
