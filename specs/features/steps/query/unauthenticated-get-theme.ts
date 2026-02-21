import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢佈景主題 {string}', async function (this: CustomWorld, stylesheet: string) {
  const response = await fetch(`${this.baseUrl}/api/themes/${stylesheet}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
