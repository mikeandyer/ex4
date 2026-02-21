import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶搜尋，關鍵字為 {string}，context 為 {string}', async function (this: CustomWorld, keyword: string, context: string) {
  const params = new URLSearchParams({ search: keyword, context });
  const response = await fetch(`${this.baseUrl}/api/search?${params}`);
  this.lastResponse = response;
});
