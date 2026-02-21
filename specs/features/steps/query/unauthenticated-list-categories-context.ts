import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢分類列表（context）
When('未認證用戶查詢分類列表，context 為 {string}', async function (this: CustomWorld, context: string) {
  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/categories?${params}`);
  this.lastResponse = response;
});
