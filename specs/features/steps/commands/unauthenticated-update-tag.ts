import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶更新標籤 {string}，名稱為 {string}', async function (this: CustomWorld, tagId: string, name: string) {
  const realId = this.ids.get(tagId) ?? tagId;
  const response = await fetch(`${this.baseUrl}/api/tags/${realId}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ name }),
  });
  this.lastResponse = response;
});
