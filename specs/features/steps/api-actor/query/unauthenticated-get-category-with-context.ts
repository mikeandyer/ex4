import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢單一分類（帶 context）
When('未認證用戶查詢分類 {string}，context 為 {string}', async function (this: CustomWorld, catId: string, context: string) {
  const realId = this.ids.get(catId) ?? catId;
  const params = new URLSearchParams({ context });
  const response = await fetch(`${this.baseUrl}/api/categories/${realId}?${params}`);
  this.lastResponse = response;
});
