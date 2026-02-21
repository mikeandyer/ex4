import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢分類列表（hide_empty 篩選）
When(/^未認證用戶查詢分類列表，hide_empty 為 (true|false)$/, async function (this: CustomWorld, hideEmpty: string) {
  const params = new URLSearchParams({ hide_empty: hideEmpty });
  const response = await fetch(`${this.baseUrl}/api/categories?${params}`);
  this.lastResponse = response;
});
