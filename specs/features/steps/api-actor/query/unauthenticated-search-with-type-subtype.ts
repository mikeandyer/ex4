import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶搜尋，關鍵字為 {string}，type 為 {string}，subtype 為 {string}', async function (this: CustomWorld, keyword: string, type: string, subtype: string) {
  const params = new URLSearchParams({ search: keyword, type, subtype });
  const response = await fetch(`${this.baseUrl}/api/search?${params}`);
  this.lastResponse = response;
});
