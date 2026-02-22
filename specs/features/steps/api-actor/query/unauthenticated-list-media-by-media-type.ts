import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢媒體列表，篩選 media_type 為 {string}', async function (this: CustomWorld, mediaType: string) {
  const params = new URLSearchParams({ media_type: mediaType });
  const response = await fetch(`${this.baseUrl}/api/media?${params}`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
