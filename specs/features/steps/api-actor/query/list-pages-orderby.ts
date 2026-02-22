import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢頁面列表，排序為 {string} 順序為 {string}', async function (this: CustomWorld, orderby: string, order: string) {
  const params = new URLSearchParams({ orderby, order });
  const response = await fetch(`${this.baseUrl}/api/pages?${params}`);

  this.lastResponse = response;

  if (response.ok) {
    const data = await response.clone().json();
    this.queryResult = data;
  }
});
