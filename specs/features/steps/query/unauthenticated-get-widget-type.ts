import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得小工具類型 {string}', async function (this: CustomWorld, widgetTypeId: string) {
  const response = await fetch(`${this.baseUrl}/api/widget-types/${widgetTypeId}`);
  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
