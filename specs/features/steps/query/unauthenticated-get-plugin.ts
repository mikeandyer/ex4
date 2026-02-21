import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢外掛 {string}', async function (this: CustomWorld, pluginId: string) {
  const response = await fetch(`${this.baseUrl}/api/plugins/${encodeURIComponent(pluginId)}`);

  this.lastResponse = response;
});
