import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶為文章 {string} 建立自動儲存，標題為 {string}', async function (this: CustomWorld, postId: string, title: string) {
  const parentDbId = this.ids.get(postId) ?? postId;

  const response = await fetch(`${this.baseUrl}/api/posts/${parentDbId}/autosaves`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ title }),
  });

  this.lastResponse = response;
});
