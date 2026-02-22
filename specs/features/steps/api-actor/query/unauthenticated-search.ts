import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶搜尋，關鍵字為 {string}', async function (this: CustomWorld, keyword: string) {
  const params = new URLSearchParams({ search: keyword });
  const response = await fetch(`${this.baseUrl}/api/search?${params}`);
  this.lastResponse = response;
});

When('未認證用戶搜尋，未提供關鍵字', async function (this: CustomWorld) {
  const response = await fetch(`${this.baseUrl}/api/search`);
  this.lastResponse = response;
});
