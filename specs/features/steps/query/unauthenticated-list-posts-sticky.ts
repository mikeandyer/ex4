import { When } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';

When(/^未認證用戶查詢文章列表，sticky 為 (true|false)$/, async function (this: CustomWorld, sticky: string) {
  const params = new URLSearchParams({ sticky });
  const response = await fetch(`${this.baseUrl}/api/posts?${params}`);

  this.lastResponse = response;
});
