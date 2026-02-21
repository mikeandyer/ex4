import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢媒體列表，offset 為 {int}，per_page 為 {int}', async function (this: CustomWorld, offset: number, perPage: number) {
  const params = new URLSearchParams({ offset: String(offset), per_page: String(perPage) });
  const response = await fetch(`${this.baseUrl}/api/media?${params}`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
