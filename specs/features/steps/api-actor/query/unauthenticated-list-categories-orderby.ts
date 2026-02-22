import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢分類列表（排序）
When('未認證用戶查詢分類列表，排序為 {string} 順序為 {string}', async function (this: CustomWorld, orderby: string, order: string) {
  const params = new URLSearchParams({ orderby, order });
  const response = await fetch(`${this.baseUrl}/api/categories?${params}`);
  this.lastResponse = response;
});
