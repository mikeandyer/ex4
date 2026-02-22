import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢文章列表，modified_after 為 {string}', async function (this: CustomWorld, modifiedAfter: string) {
  const params = new URLSearchParams({ modified_after: modifiedAfter });
  const response = await fetch(`${this.baseUrl}/api/posts?${params}`);

  this.lastResponse = response;
});
