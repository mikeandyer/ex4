import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When('未認證用戶查詢文章列表，before 為 {string}', async function (this: CustomWorld, before: string) {
  const params = new URLSearchParams({ before });
  const response = await fetch(`${this.baseUrl}/api/posts?${params}`);

  this.lastResponse = response;
});
