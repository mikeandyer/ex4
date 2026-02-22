import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶搜尋區塊目錄，term 為 {string}', async function (this: CustomWorld, term: string) {
  const params = new URLSearchParams({ term });
  const response = await fetch(`${this.baseUrl}/api/block-directory-items?${params}`);

  this.lastResponse = response;
});
