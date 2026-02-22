import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶更新導航 {string}，標題為 {string}', async function (this: CustomWorld, navId: string, title: string) {
  const resolvedId = this.ids.get(navId) ?? navId;

  const response = await fetch(`${this.baseUrl}/api/navigations/${resolvedId}`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ title }),
  });

  this.lastResponse = response;
});
