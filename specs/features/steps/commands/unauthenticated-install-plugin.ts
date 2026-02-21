import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶安裝外掛，slug 為 {string}', async function (this: CustomWorld, slug: string) {
  const response = await fetch(`${this.baseUrl}/api/plugins`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ slug }),
  });

  this.lastResponse = response;
});
