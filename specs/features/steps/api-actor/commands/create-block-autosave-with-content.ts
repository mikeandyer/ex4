import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('用戶 {string} 為區塊 {string} 建立自動儲存，content 為 {string}', async function (this: CustomWorld, userName: string, blockId: string, content: string) {
  const token = this.memo.get(`${userName}_token`) as string;
  if (!token) throw new Error(`找不到用戶 '${userName}' 的 token，請先認證`);

  const parentDbId = this.ids.get(blockId) ?? blockId;

  const response = await fetch(`${this.baseUrl}/api/blocks/${parentDbId}/autosaves`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
    },
    body: JSON.stringify({ content }),
  });

  this.lastResponse = response;
});
