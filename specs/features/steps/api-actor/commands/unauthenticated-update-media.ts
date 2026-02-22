import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶更新媒體 {string}，標題為 {string}', async function (this: CustomWorld, mediaId: string, title: string) {
  const dbId = this.ids.get(mediaId) ?? mediaId;

  const response = await fetch(`${this.baseUrl}/api/media/${dbId}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ title }),
  });

  this.lastResponse = response;
});
