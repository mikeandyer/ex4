import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢分類列表（僅 per_page）
When('未認證用戶查詢分類列表，per_page 為 {int}', async function (this: CustomWorld, perPage: number) {
  const params = new URLSearchParams({ per_page: String(perPage) });
  const response = await fetch(`${this.baseUrl}/api/categories?${params}`);
  this.lastResponse = response;
});
