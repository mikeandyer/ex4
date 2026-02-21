import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得小工具 {string}', async function (this: CustomWorld, widgetId: string) {
  const id = this.ids.get(widgetId) ?? widgetId;
  const response = await fetch(`${this.baseUrl}/api/widgets/${id}`);
  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
