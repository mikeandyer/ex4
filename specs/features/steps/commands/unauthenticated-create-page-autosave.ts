import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶為頁面 {string} 建立自動儲存，標題為 {string}', async function (this: CustomWorld, pageId: string, title: string) {
  const parentDbId = this.ids.get(pageId) ?? pageId;

  const response = await fetch(`${this.baseUrl}/api/pages/${parentDbId}/autosaves`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ title }),
  });

  this.lastResponse = response;
});
