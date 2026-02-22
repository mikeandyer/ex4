import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶為選單項目 {string} 建立自動儲存', async function (this: CustomWorld, itemId: string) {
  const resolvedItemId = this.ids.get(itemId) ?? itemId;

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items/${resolvedItemId}/autosaves`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ title: 'test' }),
  });

  this.lastResponse = response;
});

When('未認證用戶為選單項目 {string} 建立自動儲存，title 為 {string}', async function (this: CustomWorld, itemId: string, title: string) {
  const resolvedItemId = this.ids.get(itemId) ?? itemId;

  const response = await fetch(`${this.baseUrl}/api/nav-menu-items/${resolvedItemId}/autosaves`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ title }),
  });

  this.lastResponse = response;
});
