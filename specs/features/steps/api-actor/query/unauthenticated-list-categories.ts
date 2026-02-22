import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢分類列表（無參數）
When('未認證用戶查詢分類列表', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/categories`);
  this.lastResponse = response;
});
