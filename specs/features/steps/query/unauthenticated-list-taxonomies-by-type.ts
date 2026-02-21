import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢分類法列表，type 為 {string}', async function (this: CustomWorld, type: string) {
  const params = new URLSearchParams({ type });
  const response = await fetch(`${this.baseUrl}/api/taxonomies?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
