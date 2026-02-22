import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢媒體列表，after 為 {string}，before 為 {string}', async function (this: CustomWorld, after: string, before: string) {
  const params = new URLSearchParams({ after, before });
  const response = await fetch(`${this.baseUrl}/api/media?${params}`);

  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
