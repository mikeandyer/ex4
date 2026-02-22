import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶更新小工具 {string}，sidebar 為 {string}', async function (this: CustomWorld, widgetId: string, sidebar: string) {
  const id = this.ids.get(widgetId) ?? widgetId;

  const response = await fetch(`${this.baseUrl}/api/widgets/${id}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ sidebar }),
  });

  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
