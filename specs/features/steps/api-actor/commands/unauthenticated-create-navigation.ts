import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶建立導航，標題為 {string}', async function (this: CustomWorld, title: string) {
  const response = await fetch(`${this.baseUrl}/api/navigations`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ title }),
  });

  this.lastResponse = response;
});
