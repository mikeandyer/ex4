import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶為導航 {string} 建立自動儲存', async function (this: CustomWorld, navId: string) {
  const resolvedNavId = this.ids.get(navId) ?? navId;

  const response = await fetch(`${this.baseUrl}/api/navigations/${resolvedNavId}/autosaves`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ title: 'test' }),
  });

  this.lastResponse = response;
});

When('未認證用戶為導航 {string} 建立自動儲存，標題為 {string}', async function (this: CustomWorld, navId: string, title: string) {
  const resolvedNavId = this.ids.get(navId) ?? navId;

  const response = await fetch(`${this.baseUrl}/api/navigations/${resolvedNavId}/autosaves`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ title }),
  });

  this.lastResponse = response;
});
