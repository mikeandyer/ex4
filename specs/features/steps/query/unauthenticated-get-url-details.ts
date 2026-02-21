import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得網址詳細資訊，url 為 {string}', async function (this: CustomWorld, url: string) {
  const response = await fetch(`${this.baseUrl}/api/url-details?url=${encodeURIComponent(url)}`);
  this.lastResponse = response;
  this.queryResult = await response.clone().json();
});
