import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶為區塊 {string} 建立自動儲存，標題為 {string}', async function (this: CustomWorld, blockId: string, title: string) {
  const parentDbId = this.ids.get(blockId) ?? blockId;

  const response = await fetch(`${this.baseUrl}/api/blocks/${parentDbId}/autosaves`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ title }),
  });

  this.lastResponse = response;
});
