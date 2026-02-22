import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢標籤列表，hide_empty 為 {word}', async function (this: CustomWorld, hideEmpty: string) {
  const params = new URLSearchParams({ hide_empty: hideEmpty });
  const response = await fetch(`${this.baseUrl}/api/tags?${params}`);
  this.lastResponse = response;
  if (response.ok) {
    this.queryResult = await response.clone().json();
  }
});
