import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶更新外掛 {string}，status 為 {string}', async function (this: CustomWorld, pluginId: string, status: string) {
  const response = await fetch(`${this.baseUrl}/api/plugins/${encodeURIComponent(pluginId)}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ status }),
  });

  this.lastResponse = response;
});
