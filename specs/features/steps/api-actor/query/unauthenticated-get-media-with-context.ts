import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢媒體 {string}，context 為 {string}', async function (this: CustomWorld, mediaId: string, context: string) {
  const dbId = this.ids.get(mediaId) ?? mediaId;
  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/media/${dbId}?${params}`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
