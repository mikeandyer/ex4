import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢分類列表（依 parent 整數篩選，0 = 頂層）
When(/^未認證用戶查詢分類列表，parent 為 (\d+)$/, async function (this: CustomWorld, parent: string) {
  const params = new URLSearchParams({ parent });
  const response = await fetch(`${this.baseUrl}/api/categories?${params}`);
  this.lastResponse = response;
});
