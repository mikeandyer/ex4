import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢分類列表（搜尋）
When('未認證用戶查詢分類列表，搜尋 {string}', async function (this: CustomWorld, keyword: string) {
  const params = new URLSearchParams({ search: keyword });
  const response = await fetch(`${this.baseUrl}/api/categories?${params}`);
  this.lastResponse = response;
});
