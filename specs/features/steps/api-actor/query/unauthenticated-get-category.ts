import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

// Handler: Query-Handler — 未認證用戶查詢單一分類
When('未認證用戶查詢分類 {string}', async function (this: CustomWorld, catId: string) {
  const realId = this.ids.get(catId) ?? catId;
  const response = await fetch(`${this.baseUrl}/api/categories/${realId}`);
  this.lastResponse = response;
});
