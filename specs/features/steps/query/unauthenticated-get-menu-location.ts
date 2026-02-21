import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶取得選單位置 {string}', async function (this: CustomWorld, locationName: string) {
  const response = await fetch(`${this.baseUrl}/api/menu-locations/${encodeURIComponent(locationName)}`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
